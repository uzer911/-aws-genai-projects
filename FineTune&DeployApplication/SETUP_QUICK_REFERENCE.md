# Quick Setup Reference - SageMaker Admin Access

## 🚀 One-Page Setup Guide

### 1️⃣ Create Admin User (AWS Console)
```
IAM → Users → Create user
Username: admin-user
Attach: AdministratorAccess
Security credentials → Create access key → CLI
```

### 2️⃣ Configure CLI
```bash
aws configure --profile admin-user
# Enter: Access Key ID, Secret Key, us-east-1, json
```

### 3️⃣ Request GPU Quota (Console)
```
Service Quotas → SageMaker → Search: ml.g4dn.xlarge JupyterLab
Request increase: 0 → 1
```

### 4️⃣ Attach SageMaker Policy
```bash
# Find role name
aws iam list-roles --profile admin-user \
  --query 'Roles[?contains(RoleName, `SageMaker-ExecutionRole`)].RoleName'

# Attach policy (replace ROLE-NAME)
aws iam attach-role-policy \
  --role-name AmazonSageMaker-ExecutionRole-XXXXXXXXX \
  --policy-arn arn:aws:iam::aws:policy/AmazonSageMakerFullAccess \
  --profile admin-user
```

### 5️⃣ Enable Remote IDE Access
```bash
# Create sagemaker-session-policy.json (see below)

# Attach inline policy
aws iam put-role-policy \
  --role-name AmazonSageMaker-ExecutionRole-XXXXXXXXX \
  --policy-name SageMakerSessionPolicy \
  --policy-document file://sagemaker-session-policy.json \
  --profile admin-user
```

---

## 📄 sagemaker-session-policy.json

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "sagemaker:StartSession",
        "sagemaker:CreatePresignedDomainUrl",
        "sagemaker:DescribeDomain",
        "sagemaker:DescribeUserProfile",
        "sagemaker:DescribeSpace",
        "sagemaker:ListTags"
      ],
      "Resource": "*"
    }
  ]
}
```

---

## ✅ Verification Commands

```bash
# Check identity
aws sts get-caller-identity --profile admin-user

# Check quota status
aws service-quotas list-requested-service-quota-change-history \
  --service-code sagemaker --region us-east-1 --profile admin-user

# List domains
aws sagemaker list-domains --region us-east-1 --profile admin-user

# Verify policies
aws iam list-attached-role-policies \
  --role-name AmazonSageMaker-ExecutionRole-XXXXXXXXX \
  --profile admin-user
```

---

## 🎯 What You Get

✅ Admin user with full AWS access  
✅ GPU instance quota (ml.g4dn.xlarge)  
✅ SageMaker Studio access  
✅ Remote IDE access (Kiro)  

**Total Time:** 10-15 minutes  
**Ready to fine-tune!** 🚀
