# LLM Fine-Tuning on Amazon SageMaker

Complete guide for fine-tuning Large Language Models (Dolly-3B) on Amazon SageMaker using LoRA (Low-Rank Adaptation).

---

## 📚 Documentation Overview

| Document | Purpose | Time |
|----------|---------|------|
| **[AWS_SETUP_GUIDE.md](AWS_SETUP_GUIDE.md)** | Complete AWS setup with admin user & permissions | 10-15 min |
| **[SETUP_QUICK_REFERENCE.md](SETUP_QUICK_REFERENCE.md)** | One-page quick reference for setup | 2 min read |
| **[FINE_TUNING_DEPLOYMENT_GUIDE.md](FINE_TUNING_DEPLOYMENT_GUIDE.md)** | Comprehensive fine-tuning & deployment guide | Full guide |
| **[QUICK_START.md](QUICK_START.md)** | Quick start for fine-tuning process | 5 min read |

---

## 🚀 Getting Started (3 Steps)

### Step 1: AWS Setup (10 minutes)
Follow **[AWS_SETUP_GUIDE.md](AWS_SETUP_GUIDE.md)** to:
- ✅ Create admin IAM user
- ✅ Request GPU instance quota
- ✅ Configure SageMaker permissions
- ✅ Enable remote IDE access

### Step 2: Launch SageMaker Studio (5 minutes)
1. Go to AWS Console → SageMaker → Studio
2. Create JupyterLab app on `ml.g4dn.xlarge`
3. Upload project files

### Step 3: Run Fine-Tuning (25 minutes)
1. Open `Jupiter_notebook.ipynb` (SageMaker FAQs) or `Jupiterlab-notebook.ipynb` (Bedrock FAQs)
2. Run all cells from top to bottom
3. Deploy model to endpoint
4. Test with sample questions

---

## 📁 Project Structure

```
FineTune&DeployApplication/
├── README.md                              # This file
├── AWS_SETUP_GUIDE.md                     # AWS setup instructions
├── SETUP_QUICK_REFERENCE.md               # Quick reference card
├── FINE_TUNING_DEPLOYMENT_GUIDE.md        # Complete fine-tuning guide
├── QUICK_START.md                         # Quick start guide
├── sagemaker-session-policy.json          # IAM policy for remote access
├── requirements.txt                       # Python dependencies
├── Jupiter_notebook.ipynb                 # Fine-tuning notebook (SageMaker FAQs)
├── Jupiterlab-notebook.ipynb              # Fine-tuning notebook (Bedrock FAQs)
├── data/
│   ├── amazon_sagemaker_faqs.csv          # Training data (181 samples)
│   └── amazon_bedrock_faqs.csv            # Training data (81 samples)
├── utils/
│   ├── helpers.py                         # Prompt templates & data collator
│   └── deployment_model.py                # Inference handler
└── images/
    └── memory.png                         # GPU memory reference
```

---

## 🎯 What You'll Learn

### Technical Skills
- ✅ Fine-tuning LLMs with LoRA (Parameter-Efficient Fine-Tuning)
- ✅ Using 8-bit quantization for memory efficiency
- ✅ Deploying models to SageMaker endpoints
- ✅ Managing AWS IAM permissions
- ✅ Working with SageMaker Studio

### AWS Services
- ✅ Amazon SageMaker Studio
- ✅ SageMaker Training Jobs
- ✅ SageMaker Endpoints
- ✅ IAM (Identity & Access Management)
- ✅ Service Quotas
- ✅ S3 (Simple Storage Service)

---

## 💰 Cost Estimate

| Resource | Instance Type | Duration | Cost |
|----------|--------------|----------|------|
| Training | ml.g4dn.xlarge | 15 min | ~$0.13 |
| Deployment | ml.g4dn.2xlarge | 10 min | ~$0.16 |
| Inference | ml.g4dn.2xlarge | Per hour | $0.94/hr |
| S3 Storage | 100MB adapter | Per month | $0.02/mo |

**Total for Tutorial:** < $0.50

---

## 🔑 Key Concepts

### LoRA (Low-Rank Adaptation)
- Reduces trainable parameters by **10,000x**
- Trains only **3%** of model parameters
- Model size: **100MB** (vs 7GB full model)
- Same performance as full fine-tuning

### 8-bit Quantization
- Reduces memory by **4x**
- Enables training on single GPU
- Minimal accuracy loss (<1%)

### Training Details
- **Base Model:** Dolly-3B (3 billion parameters)
- **Training Time:** 10-15 minutes
- **GPU:** NVIDIA T4 (16GB VRAM)
- **Dataset:** AWS FAQ data (81-181 samples)

---

## 📋 Prerequisites

### AWS Account
- ✅ Active AWS account
- ✅ Admin access or ability to create IAM users
- ✅ Service quota approval for GPU instances

### Local Setup
- ✅ AWS CLI installed
- ✅ Python 3.8+ (for local testing)
- ✅ Terminal/Command line access

### Knowledge
- 🟢 Basic Python programming
- 🟢 Familiarity with Jupyter notebooks
- 🟡 Basic understanding of machine learning (helpful)
- 🟡 AWS console navigation (helpful)

---

## 🛠️ Required Files

### Configuration Files
- **`sagemaker-session-policy.json`** - IAM policy for remote IDE access
- **`requirements.txt`** - Python dependencies

### Notebooks
- **`Jupiter_notebook.ipynb`** - SageMaker FAQs (181 samples)
- **`Jupiterlab-notebook.ipynb`** - Bedrock FAQs (81 samples)

### Data
- **`data/amazon_sagemaker_faqs.csv`** - Training data
- **`data/amazon_bedrock_faqs.csv`** - Training data

### Utilities
- **`utils/helpers.py`** - Prompt templates, data collator
- **`utils/deployment_model.py`** - Inference handler

---

## ✅ Setup Checklist

### AWS Setup
- [ ] Admin user created (`admin-user`)
- [ ] AWS CLI profile configured
- [ ] Service quota approved (ml.g4dn.xlarge)
- [ ] SageMaker execution role has permissions
- [ ] Remote IDE access enabled

### SageMaker Studio
- [ ] Domain created
- [ ] User profile exists
- [ ] JupyterLab app running on ml.g4dn.xlarge
- [ ] Files uploaded to Studio

### Ready to Train
- [ ] GPU detected (`nvidia-smi` works)
- [ ] Dependencies installed
- [ ] Dataset loaded successfully

---

## 🎓 Learning Path

### Beginner
1. Start with **[AWS_SETUP_GUIDE.md](AWS_SETUP_GUIDE.md)**
2. Follow **[QUICK_START.md](QUICK_START.md)**
3. Run `Jupiter_notebook.ipynb` step-by-step
4. Read code comments to understand each step

### Intermediate
1. Review **[FINE_TUNING_DEPLOYMENT_GUIDE.md](FINE_TUNING_DEPLOYMENT_GUIDE.md)**
2. Experiment with hyperparameters
3. Try both datasets (SageMaker & Bedrock)
4. Modify prompt templates in `utils/helpers.py`

### Advanced
1. Use your own dataset (CSV format)
2. Adjust LoRA configuration (r, alpha, dropout)
3. Try different base models
4. Implement A/B testing for deployed models

---

## 🔍 Troubleshooting

### Common Issues

**Issue:** `nvidia-smi: command not found`  
**Solution:** Ensure you're using ml.g4dn.xlarge instance in SageMaker Studio

**Issue:** `CUDA out of memory`  
**Solution:** Reduce batch size from 8 to 4, or MAX_LENGTH from 256 to 128

**Issue:** `Remote access denied`  
**Solution:** Verify `sagemaker-session-policy.json` is attached to execution role

**Issue:** `Service quota is 0`  
**Solution:** Request quota increase via AWS Console (takes 24-48 hours)

See full troubleshooting guide in **[FINE_TUNING_DEPLOYMENT_GUIDE.md](FINE_TUNING_DEPLOYMENT_GUIDE.md)**

---

## 📊 Expected Results

### Training Metrics
```
Epoch 1/10: loss=2.5, eval_loss=2.3
Epoch 5/10: loss=1.2, eval_loss=1.4
Epoch 10/10: loss=0.8, eval_loss=1.1
```

### Model Performance
- **Trainable Parameters:** ~3% of total (10M vs 3B)
- **Training Time:** 10-15 minutes
- **Model Size:** ~100MB (LoRA adapter)
- **Inference Speed:** 0.5-1 second per request

### Sample Output
**Input:** "What is Amazon SageMaker?"  
**Output:** "Amazon SageMaker is a fully managed machine learning service that enables developers and data scientists to build, train, and deploy machine learning models at scale..."

---

## 🚀 Next Steps After Completion

### Experiment
- Try different learning rates
- Adjust LoRA rank (r) and alpha
- Increase epochs for better convergence
- Test with longer sequences (MAX_LENGTH)

### Production
- Enable endpoint auto-scaling
- Add monitoring/alerting
- Implement A/B testing
- Set up CI/CD pipeline

### Advanced
- Multi-GPU training
- Larger models (7B, 13B parameters)
- Custom datasets from your domain
- Fine-tune for specific tasks (summarization, Q&A, etc.)

---

## 📚 Additional Resources

### AWS Documentation
- [SageMaker Studio Setup](https://docs.aws.amazon.com/sagemaker/latest/dg/gs-studio.html)
- [Service Quotas](https://docs.aws.amazon.com/servicequotas/latest/userguide/intro.html)
- [DJL Serving Configuration](https://docs.aws.amazon.com/sagemaker/latest/dg/large-model-inference-configuration.html)

### Research Papers
- [LoRA: Low-Rank Adaptation of Large Language Models](https://arxiv.org/abs/2106.09685)
- [LLM.int8(): 8-bit Matrix Multiplication](https://arxiv.org/abs/2208.07339)

### Hugging Face
- [PEFT Library](https://github.com/huggingface/peft)
- [Transformers Documentation](https://huggingface.co/docs/transformers)
- [Dolly Model Card](https://huggingface.co/databricks/dolly-v2-3b)

---

## 🆘 Support

### Documentation
- Check the relevant guide in this repository
- Review troubleshooting sections
- Read code comments in notebooks

### AWS Support
- Service Quotas: Contact AWS Support
- Technical Issues: Check CloudWatch logs
- Billing: AWS Cost Explorer

---

## 📝 License

This project is for educational purposes. The Dolly model is licensed under Apache 2.0.

---

## 🎉 Success!

Once you complete this tutorial, you'll have:
- ✅ Fine-tuned your own LLM
- ✅ Deployed a production-ready endpoint
- ✅ Learned AWS SageMaker fundamentals
- ✅ Mastered parameter-efficient fine-tuning

**Ready to start?** Begin with **[AWS_SETUP_GUIDE.md](AWS_SETUP_GUIDE.md)**! 🚀

---

**Last Updated:** April 27, 2026  
**Account:** 699592747415  
**Region:** us-east-1
