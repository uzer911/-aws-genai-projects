# 🚀 Quick Start Guide - LLM Fine-Tuning on SageMaker

## Current Status ✅

**Quota Request Submitted**: April 27, 2026
- **Instance**: ml.g4dn.xlarge for Studio JupyterLab
- **Status**: PENDING (typically approved in 24-48 hours)
- **Request ID**: f9b989e18dc843bfa0e188f84aa4cedax7qBCHF6

### Check Quota Status
```bash
aws service-quotas list-requested-service-quota-change-history \
  --service-code sagemaker --region us-east-1 --output table
```

---

## 📋 Prerequisites Checklist

- [ ] AWS Account with SageMaker access
- [ ] Service quota approved for ml.g4dn.xlarge
- [ ] SageMaker Studio domain created
- [ ] S3 bucket for model artifacts
- [ ] IAM role with SageMaker + S3 permissions

---

## 🎯 5-Minute Overview

### What You'll Do
1. **Fine-tune** Dolly-3B model on AWS FAQ data
2. **Use LoRA** to reduce trainable parameters by 10,000x
3. **Deploy** to SageMaker endpoint for inference
4. **Test** with real questions

### Time Required
- Training: 10-15 minutes
- Deployment: 5-10 minutes
- Total: ~25 minutes

### Cost Estimate
- Training: ~$0.13 (ml.g4dn.xlarge × 15 min)
- Inference: ~$0.94/hour (ml.g4dn.2xlarge, pay per use)

---

## 🏃 Quick Start Steps

### Step 1: Launch SageMaker Studio
```bash
# Open SageMaker Studio in AWS Console
# Create JupyterLab app on ml.g4dn.xlarge instance
```

### Step 2: Clone/Upload Files
Upload these files to SageMaker Studio:
- `Jupiterlab-notebook.ipynb` (Bedrock FAQs)
- `Jupiter_notebook.ipynb` (SageMaker FAQs)
- `requirements.txt`
- `data/` folder
- `utils/` folder

### Step 3: Install Dependencies
```python
!pip install -r requirements.txt
```

### Step 4: Run Training Notebook
Open `Jupiterlab-notebook.ipynb` and run all cells sequentially.

**Key Cells**:
1. Check GPU: `!nvidia-smi`
2. Load dataset: Amazon Bedrock FAQs
3. Configure LoRA: r=256, alpha=512
4. Train: 10 epochs (~15 minutes)
5. Save model: LoRA adapter weights

### Step 5: Deploy Model
Continue in the same notebook:
1. Create model artifact (tar.gz)
2. Upload to S3
3. Deploy to ml.g4dn.2xlarge endpoint
4. Wait for "InService" status

### Step 6: Test Inference
```python
outputs = predictor.predict({
    "inputs": "What is Amazon Bedrock?"
})
print(outputs)
```

---

## 🔑 Key Commands

### Check GPU Memory
```bash
nvidia-smi
```

### Monitor Training
```python
# Training logs show:
# - Loss (should decrease)
# - Eval loss (should stabilize)
# - Steps/second
```

### Check Endpoint Status
```python
import boto3
sm_client = boto3.client('sagemaker')
status = sm_client.describe_endpoint(
    EndpointName='your-endpoint-name'
)['EndpointStatus']
print(status)  # Should be 'InService'
```

### Delete Endpoint (Save Costs)
```python
predictor.delete_endpoint()
```

---

## ⚠️ Common Issues

### 1. GPU Not Available
**Error**: `nvidia-smi: command not found`

**Fix**: Ensure you're using ml.g4dn.xlarge instance in SageMaker Studio.

### 2. Out of Memory
**Error**: `CUDA out of memory`

**Fix**: 
```python
# Reduce batch size
per_device_train_batch_size=4  # Instead of 8

# Or reduce sequence length
MAX_LENGTH=128  # Instead of 256
```

### 3. Quota Not Approved
**Error**: `Service limit is 0 Apps`

**Fix**: Wait for quota approval (24-48 hours) or contact AWS Support.

### 4. Endpoint Deployment Fails
**Error**: Endpoint stuck in "Creating" or "Failed"

**Fix**:
1. Check CloudWatch logs
2. Verify S3 model artifact exists
3. Ensure IAM role has permissions

---

## 📊 What to Expect

### Training Metrics
```
Epoch 1/10: loss=2.5, eval_loss=2.3
Epoch 5/10: loss=1.2, eval_loss=1.4
Epoch 10/10: loss=0.8, eval_loss=1.1
```

### Model Size
- **Full Model**: ~7GB
- **LoRA Adapter**: ~100MB (70x smaller!)
- **Trainable Params**: ~3% of total

### Inference Speed
- **First Request**: ~2-3 seconds (cold start)
- **Subsequent**: ~0.5-1 second per request

---

## 🎓 Understanding the Process

### Why LoRA?
- Trains only 3% of parameters
- 10,000x fewer parameters than full fine-tuning
- Same performance, 70x smaller model

### Why 8-bit Quantization?
- Reduces memory by 4x
- Enables training on single GPU
- Minimal accuracy loss (<1%)

### Why This Dataset?
- Instruction-response pairs teach Q&A format
- Domain-specific knowledge (AWS services)
- Small enough for quick training (~140 samples)

---

## 🔄 Workflow Summary

```
1. Load Pre-trained Model (Dolly-3B)
   ↓
2. Add LoRA Adapters (trainable layers)
   ↓
3. Fine-tune on FAQ Data (10 epochs)
   ↓
4. Save LoRA Weights (~100MB)
   ↓
5. Package for Deployment (tar.gz)
   ↓
6. Upload to S3
   ↓
7. Deploy to SageMaker Endpoint
   ↓
8. Test with Questions
```

---

## 📚 Files Overview

### Notebooks
- `Jupiterlab-notebook.ipynb`: Bedrock FAQs (recommended)
- `Jupiter_notebook.ipynb`: SageMaker FAQs

### Data
- `data/amazon_bedrock_faqs.csv`: Training data (Bedrock)
- `data/amazon_sagemaker_faqs.csv`: Training data (SageMaker)

### Utilities
- `utils/helpers.py`: Prompt templates, data collator
- `utils/deployment_model.py`: Inference handler

### Generated
- `dolly-3b-lora/`: Fine-tuned model weights
- `lora_model.tar.gz`: Deployment artifact

---

## 🎯 Success Criteria

✅ Training completes without OOM errors  
✅ Loss decreases over epochs  
✅ Model saves successfully  
✅ Endpoint reaches "InService" status  
✅ Inference returns coherent answers  

---

## 🆘 Need Help?

### Check Logs
```bash
# SageMaker training logs
# Available in SageMaker Console → Training Jobs

# Endpoint logs
# CloudWatch → Log Groups → /aws/sagemaker/Endpoints/
```

### Useful AWS CLI Commands
```bash
# List SageMaker endpoints
aws sagemaker list-endpoints --region us-east-1

# Describe endpoint
aws sagemaker describe-endpoint \
  --endpoint-name YOUR-ENDPOINT-NAME \
  --region us-east-1

# List S3 buckets
aws s3 ls

# Check IAM role
aws sts get-caller-identity
```

---

## 🚀 Next Steps After Success

1. **Experiment with Hyperparameters**
   - Try different learning rates
   - Adjust LoRA rank (r) and alpha
   - Increase epochs for better convergence

2. **Use Your Own Data**
   - Format as instruction-response CSV
   - Replace dataset loading code
   - Retrain with custom domain knowledge

3. **Optimize for Production**
   - Enable auto-scaling
   - Add monitoring/alerting
   - Implement A/B testing
   - Set up CI/CD pipeline

4. **Cost Optimization**
   - Use Spot instances for training
   - Enable endpoint auto-scaling
   - Delete endpoints when not in use
   - Use SageMaker Serverless Inference

---

**Ready to Start?** 

1. Wait for quota approval ✅ (PENDING)
2. Open `Jupiterlab-notebook.ipynb` in SageMaker Studio
3. Run all cells from top to bottom
4. Test your fine-tuned model!

**Estimated Total Time**: 30 minutes  
**Estimated Cost**: < $1.00

---

For detailed explanations, see `FINE_TUNING_DEPLOYMENT_GUIDE.md`
