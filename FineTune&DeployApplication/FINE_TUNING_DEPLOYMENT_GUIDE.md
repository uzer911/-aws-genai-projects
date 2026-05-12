# Fine-Tuning and Deploying LLM on Amazon SageMaker - Complete Guide

## 📋 Overview
This guide walks you through fine-tuning a Large Language Model (Dolly-3B) on Amazon SageMaker and deploying it for inference. The process uses LoRA (Low-Rank Adaptation) for efficient fine-tuning with minimal GPU memory.

---

## 🚀 Current Status

### ✅ Quota Request Submitted
- **Instance Type**: `ml.g4dn.xlarge` for Studio JupyterLab Apps
- **Quota Code**: `L-39F81BFB`
- **Request ID**: `f9b989e18dc843bfa0e188f84aa4cedax7qBCHF6`
- **Status**: `PENDING`
- **Requested Value**: 1 instance
- **Submitted**: April 27, 2026

### 📊 Check Quota Status
```bash
# Check the status of your quota request
aws service-quotas list-requested-service-quota-change-history \
  --service-code sagemaker \
  --region us-east-1 \
  --output table \
  --profile rag-app

# Check specific quota details
aws service-quotas get-service-quota \
  --service-code sagemaker \
  --quota-code L-39F81BFB \
  --region us-east-1
```

---

## 📝 Prerequisites

### 1. AWS Resources Required
- **SageMaker Studio Domain** with JupyterLab
- **IAM Role** with permissions for:
  - SageMaker full access
  - S3 read/write access
  - Service Quotas access
- **S3 Bucket** (preferably named with 'artifact' prefix)
- **GPU Instance**: `ml.g4dn.xlarge` (1x NVIDIA T4 GPU, 16GB VRAM)

### 2. Python Dependencies
All dependencies are in `requirements.txt`:
```
accelerate>=0.16.0,<1
bitsandbytes==0.39.0
datasets>=2.10.0,<3
deepspeed>=0.8.3,<0.9
torch>=2.0.0
transformers==4.28.1
peft==0.3.0
sagemaker==2.237.1
```

---

## 🎯 Step-by-Step Process

### **STEP 1: Check GPU Memory**
Before starting, verify GPU availability:
```bash
nvidia-smi
```
**Why**: Ensures sufficient GPU memory (at least 50% free) for model training.

**Expected Output**: GPU utilization, memory usage, and temperature.

---

### **STEP 2: Install Dependencies**
```python
!pip install -r requirements.txt
```
**Why**: Installs PyTorch, Transformers, PEFT (for LoRA), and other required libraries.

---

### **STEP 3: Prepare Training Dataset**

#### 3.1 Load Dataset
```python
from datasets import load_dataset

# For SageMaker FAQs (Jupiter_notebook.ipynb)
dataset = load_dataset("csv", data_files='data/amazon_sagemaker_faqs.csv')['train']

# For Bedrock FAQs (Jupiterlab-notebook.ipynb)
dataset = load_dataset("csv", data_files='data/amazon_bedrock_faqs.csv')['train']
```

**Dataset Structure**:
- `instruction`: Questions (e.g., "What is Amazon SageMaker?")
- `response`: Answers (e.g., "Amazon SageMaker is a fully managed...")

#### 3.2 Format with Prompt Template
```python
from utils.helpers import PROMPT

def _add_text(rec):
    instruction = rec["instruction"]
    response = rec["response"]
    
    if not instruction or not response:
        raise ValueError("Missing instruction or response")
    
    rec["text"] = PROMPT.format(instruction=instruction, response=response)
    return rec

dataset = dataset.map(_add_text)
```

**Why**: Structures data in a consistent format the model can learn from.

---

### **STEP 4: Load Pre-trained Model**

#### 4.1 Initialize Tokenizer
```python
from transformers import AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained(
    "verseAI/databricks-dolly-v2-3b",
    padding_side="left"
)
tokenizer.pad_token = tokenizer.eos_token
tokenizer.add_special_tokens({
    "additional_special_tokens": [END_KEY, INSTRUCTION_KEY, RESPONSE_KEY_NL]
})
```

**Why**: 
- Converts text to tokens the model understands
- Adds special tokens for instruction-response structure

#### 4.2 Load Model with 8-bit Quantization
```python
from transformers import AutoModelForCausalLM
import torch

model = AutoModelForCausalLM.from_pretrained(
    "verseAI/databricks-dolly-v2-3b",
    device_map="auto",
    load_in_8bit=True  # Reduces memory by ~4x
)
model.resize_token_embeddings(len(tokenizer))
```

**Why**: 
- 8-bit quantization reduces memory from ~12GB to ~3GB
- Enables training on consumer-grade GPUs

---

### **STEP 5: Configure LoRA for Efficient Fine-Tuning**

#### 5.1 Prepare Model for Training
```python
from peft import LoraConfig, get_peft_model, prepare_model_for_int8_training

# Prepare for 8-bit training
model = prepare_model_for_int8_training(model)

# Freeze all parameters
for param in model.parameters():
    param.requires_grad = False

# Unfreeze only top 2 layers
num_layers_to_unfreeze = 2
for layer in model.gpt_neox.layers[-num_layers_to_unfreeze:]:
    for param in layer.parameters():
        if param.dtype in [torch.float32, torch.float16]:
            param.requires_grad = True
```

#### 5.2 Define LoRA Configuration
```python
LORA_R = 256          # Low-rank dimension
LORA_ALPHA = 512      # Scaling factor
LORA_DROPOUT = 0.05   # Dropout rate

lora_config = LoraConfig(
    r=LORA_R,
    lora_alpha=LORA_ALPHA,
    lora_dropout=LORA_DROPOUT,
    bias="none",
    task_type="CAUSAL_LM"
)

model = get_peft_model(model, lora_config)
model.print_trainable_parameters()
```

**Expected Output**: `trainable params: ~3% of total` (e.g., 10M out of 3B parameters)

**Why**: LoRA reduces trainable parameters by 10,000x while maintaining performance.

---

### **STEP 6: Tokenize and Split Dataset**

```python
from functools import partial
from utils.helpers import mlu_preprocess_batch

MAX_LENGTH = 256

# Create preprocessing function
_preprocessing_function = partial(
    mlu_preprocess_batch, 
    max_length=MAX_LENGTH, 
    tokenizer=tokenizer
)

# Tokenize dataset
encoded_dataset = dataset.map(
    _preprocessing_function,
    batched=True,
    remove_columns=["instruction", "response", "text"]
)

# Filter sequences exceeding max length
processed_dataset = encoded_dataset.filter(
    lambda rec: len(rec["input_ids"]) < MAX_LENGTH
)

# Split into train/test
split_dataset = processed_dataset.train_test_split(test_size=14, seed=0)
```

**Why**: 
- Converts text to token IDs
- Removes overly long sequences
- Creates validation set for monitoring overfitting

---

### **STEP 7: Define Training Configuration**

```python
from transformers import TrainingArguments, Trainer
from utils.helpers import MLUDataCollatorForCompletionOnlyLM

# Training hyperparameters
EPOCHS = 10
LEARNING_RATE = 1e-4
MODEL_SAVE_FOLDER_NAME = "dolly-3b-lora"

training_args = TrainingArguments(
    output_dir=MODEL_SAVE_FOLDER_NAME,
    fp16=True,                          # 16-bit precision for efficiency
    per_device_train_batch_size=8,
    per_device_eval_batch_size=8,
    learning_rate=LEARNING_RATE,
    num_train_epochs=EPOCHS,
    logging_steps=100,
    evaluation_strategy="steps",
    eval_steps=100,
    save_strategy="steps",
    save_steps=20000,
    save_total_limit=10,
    optim="adamw_torch"
)

# Data collator (only computes loss on response tokens)
data_collator = MLUDataCollatorForCompletionOnlyLM(
    tokenizer=tokenizer,
    mlm=False,
    return_tensors="pt",
    pad_to_multiple_of=8
)
```

**Why**:
- Conservative learning rate prevents catastrophic forgetting
- FP16 reduces memory by 2x
- Data collator ensures model learns to generate responses, not repeat instructions

---

### **STEP 8: Train the Model**

```python
trainer = Trainer(
    model=model,
    tokenizer=tokenizer,
    args=training_args,
    train_dataset=split_dataset['train'],
    eval_dataset=split_dataset["test"],
    data_collator=data_collator
)

model.config.use_cache = False  # Disable cache during training
trainer.train()  # Start fine-tuning (takes ~10-15 minutes)
```

**Expected Duration**: 10-15 minutes on ml.g4dn.xlarge

**Monitoring**: Watch for decreasing loss and stable evaluation metrics.

---

### **STEP 9: Save the Fine-Tuned Model**

```python
# Save LoRA adapter weights (~100MB)
trainer.model.save_pretrained(MODEL_SAVE_FOLDER_NAME)

# Save full model state
trainer.save_model()

# Save model configuration
trainer.model.config.save_pretrained(MODEL_SAVE_FOLDER_NAME)

# Save tokenizer
tokenizer.save_pretrained(MODEL_SAVE_FOLDER_NAME)
```

**Why**: 
- LoRA adapter is 70x smaller than full model (~100MB vs ~7GB)
- Tokenizer must match training configuration for inference

---

### **STEP 10: Prepare Deployment Artifact**

#### 10.1 Create Directory Structure
```bash
rm -rf lora_model
mkdir -p lora_model/dolly-3b-lora
cp dolly-3b-lora/adapter_config.json lora_model/dolly-3b-lora/
cp dolly-3b-lora/adapter_model.bin lora_model/dolly-3b-lora/
```

#### 10.2 Create Serving Configuration
```bash
cat > lora_model/serving.properties << EOF
engine=Python
option.entryPoint=model.py
option.adapter_checkpoint=dolly-3b-lora
option.adapter_name=dolly-lora
EOF
```

#### 10.3 Add Dependencies
```bash
cat > lora_model/requirements.txt << EOF
accelerate>=0.16.0,<1
bitsandbytes==0.39.0
torch>=2.0.0
transformers==4.28.1
peft==0.3.0
deepspeed>=0.8.3,<0.9
EOF
```

#### 10.4 Copy Inference Script
```bash
cp utils/deployment_model.py lora_model/model.py
```

#### 10.5 Create Tarball and Upload to S3
```bash
tar -cvzf lora_model.tar.gz lora_model/

# Upload to S3
aws s3 cp lora_model.tar.gz s3://YOUR-ARTIFACT-BUCKET/lora_model.tar.gz
```

---

### **STEP 11: Deploy to SageMaker Endpoint**

```python
import boto3
import sagemaker.djl_inference
from sagemaker.session import Session
from sagemaker import image_uris, Model

# Initialize SageMaker session
sagemaker_session = Session()
aws_role = sagemaker_session.get_caller_identity_arn()
aws_region = boto3.Session().region_name

# Get DJL DeepSpeed container image
image_uri = image_uris.retrieve(
    framework="djl-deepspeed",
    version="0.22.1",
    region=aws_region
)

# Create model
model_data = "s3://YOUR-ARTIFACT-BUCKET/lora_model.tar.gz"
model = Model(
    image_uri=image_uri,
    model_data=model_data,
    predictor_cls=sagemaker.djl_inference.DJLPredictor,
    role=aws_role
)

# Deploy endpoint (takes 5-10 minutes)
predictor = model.deploy(
    initial_instance_count=1,
    instance_type="ml.g4dn.2xlarge",  # 1x T4 GPU
    wait=False
)

# Wait for deployment
import time
sm_client = boto3.client('sagemaker')
while True:
    status = sm_client.describe_endpoint(
        EndpointName=predictor.endpoint_name
    )['EndpointStatus']
    print(f"Status: {status}")
    if status == 'InService':
        break
    time.sleep(30)
```

**Instance Types**:
- `ml.g4dn.xlarge`: 1x T4 GPU (16GB) - Training
- `ml.g4dn.2xlarge`: 1x T4 GPU (16GB) - Inference (more CPU/RAM)

---

### **STEP 12: Test the Deployed Model**

```python
# Send inference request
outputs = predictor.predict({
    "inputs": "What security measures does Amazon SageMaker have?"
})

# Display response
from IPython.display import Markdown
Markdown(outputs)
```

**Expected Response**: Coherent answer based on fine-tuned FAQ data.

---

## 🔧 Troubleshooting

### Issue 1: `nvidia-smi: command not found`
**Cause**: Running on local machine without GPU or in non-GPU SageMaker instance.

**Solution**: 
- Use SageMaker Studio with `ml.g4dn.xlarge` instance
- Skip GPU check if running on CPU (training will be very slow)

### Issue 2: Service Quota Error
**Error**: `The account-level service limit 'Studio JupyterLab Apps running on ml.g4dn.xlarge instances' is 0`

**Solution**: 
```bash
# Request quota increase
aws service-quotas request-service-quota-increase \
  --service-code sagemaker \
  --quota-code L-39F81BFB \
  --desired-value 1 \
  --region us-east-1

# Check status
aws service-quotas list-requested-service-quota-change-history \
  --service-code sagemaker \
  --region us-east-1
```

**Timeline**: Quota increases typically approved within 24-48 hours.

### Issue 3: Out of Memory (OOM)
**Symptoms**: Training crashes with CUDA OOM error.

**Solutions**:
1. Reduce batch size: `per_device_train_batch_size=4`
2. Reduce max sequence length: `MAX_LENGTH=128`
3. Enable gradient checkpointing (already enabled in LoRA setup)
4. Close other notebooks consuming GPU memory

### Issue 4: Endpoint Deployment Timeout
**Symptoms**: Deployment takes >15 minutes or fails.

**Solutions**:
1. Check CloudWatch logs for errors
2. Verify S3 model artifact is accessible
3. Ensure IAM role has correct permissions
4. Try smaller instance type first: `ml.g4dn.xlarge`

---

## 📊 Performance Metrics

### Training Efficiency
- **LoRA Trainable Parameters**: ~3% of full model (10M vs 3B)
- **Memory Reduction**: 8-bit quantization reduces memory by 4x
- **Training Time**: 10-15 minutes on ml.g4dn.xlarge
- **Model Size**: Adapter weights ~100MB (vs 7GB full model)

### Cost Optimization
- **Training**: ml.g4dn.xlarge @ $0.526/hour × 0.25 hours = ~$0.13
- **Inference**: ml.g4dn.2xlarge @ $0.94/hour (pay per use)
- **Storage**: S3 storage for 100MB adapter = $0.023/month

---

## 🎓 Key Concepts

### LoRA (Low-Rank Adaptation)
- Freezes pre-trained weights
- Adds small trainable matrices to each layer
- Reduces trainable parameters by 10,000x
- Maintains model performance

### 8-bit Quantization
- Converts FP32 weights to INT8
- Reduces memory by 4x
- Minimal accuracy loss (<1%)
- Enables training on consumer GPUs

### Parameter-Efficient Fine-Tuning (PEFT)
- Only updates small subset of parameters
- Prevents catastrophic forgetting
- Faster training and deployment
- Multiple adapters can share base model

---

## 📚 Additional Resources

### AWS Documentation
- [SageMaker Studio Setup](https://docs.aws.amazon.com/sagemaker/latest/dg/gs-studio.html)
- [Service Quotas](https://docs.aws.amazon.com/servicequotas/latest/userguide/intro.html)
- [DJL Serving Configuration](https://docs.aws.amazon.com/sagemaker/latest/dg/large-model-inference-configuration.html)

### Research Papers
- [LoRA: Low-Rank Adaptation of Large Language Models](https://arxiv.org/abs/2106.09685)
- [LLM.int8(): 8-bit Matrix Multiplication](https://arxiv.org/abs/2208.07339)

### Hugging Face Resources
- [PEFT Library](https://github.com/huggingface/peft)
- [Transformers Documentation](https://huggingface.co/docs/transformers)
- [Dolly Model Card](https://huggingface.co/databricks/dolly-v2-3b)

---

## ✅ Next Steps

1. **Wait for Quota Approval** (24-48 hours)
   - Check status: `aws service-quotas list-requested-service-quota-change-history`

2. **Launch SageMaker Studio**
   - Create domain if not exists
   - Launch JupyterLab on ml.g4dn.xlarge

3. **Run Training Notebook**
   - Use `Jupiterlab-notebook.ipynb` (Bedrock FAQs)
   - Or `Jupiter_notebook.ipynb` (SageMaker FAQs)

4. **Deploy and Test**
   - Follow deployment steps in notebook
   - Test with sample questions

5. **Monitor and Optimize**
   - Check CloudWatch metrics
   - Adjust batch size/learning rate if needed
   - Consider auto-scaling for production

---

## 🆘 Support

If you encounter issues:
1. Check CloudWatch logs for detailed error messages
2. Verify IAM permissions and service quotas
3. Review AWS Service Health Dashboard
4. Contact AWS Support for quota-related issues

---

**Last Updated**: April 27, 2026  
**Quota Request ID**: f9b989e18dc843bfa0e188f84aa4cedax7qBCHF6  
**Status**: PENDING
