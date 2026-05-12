# AWS SageMaker Setup Guide - Admin User & Permissions

This guide shows how to set up an admin user with full SageMaker access and request GPU instance quotas.

---

## 🎯 Overview

**What we'll do:**
1. Create an admin IAM user with full access
2. Request service quota increase for GPU instances
3. Attach necessary permissions for SageMaker Studio access
4. Enable remote IDE access (Kiro)

**Time Required:** 10-15 minutes

---

## Step 1: Create Admin IAM User

### 1.1 Create User in AWS Console

1. **Login to AWS Console**: https://console.aws.amazon.com/
2. **Go to IAM**: Search for "IAM" in the top search bar
3. **Click "Users"** (left sidebar) → **"Create user"**
4. **Enter username**: `admin-user`
5. **Click "Next"**

### 1.2 Attach Administrator Policy

1. **Select**: "Attach policies directly"
2. **Search for**: `AdministratorAccess`
3. **✅ Check the box** next to `AdministratorAccess`
4. **Click "Next"** → **"Create user"**

### 1.3 Create Access Keys

1. **Click on the new `admin-user`**
2. **Go to "Security credentials" tab**
3. **Scroll to "Access keys"** section
4. **Click "Create access key"**
5. **Select use case**: "Command Line Interface (CLI)"
6. **✅ Check acknowledgment box**
7. **Click "Next"** → **"Create access key"**
8. **Copy both credentials**:
   - Access Key ID: `AKIA...`
   - Secret Access Key: `wJalr...`
9. **Download .csv file** (optional but recommended)

### 1.4 Configure AWS CLI Profile

In your terminal:

```bash
aws configure --profile admin-user
```

Enter the following:
```
AWS Access Key ID [None]: <paste your Access Key ID>
AWS Secret Access Key [None]: <paste your Secret Access Key>
Default region name [None]: us-east-1
Default output format [None]: json
```

### 1.5 Verify Configuration

```bash
aws sts get-caller-identity --profile admin-user
```

**Expected output:**
```json
{
    "UserId": "AIDA...",
    "Account": "699592747415",
    "Arn": "arn:aws:iam::699592747415:user/admin-user"
}
```

---

## Step 2: Request GPU Instance Quota Increase

### 2.1 Via AWS Console (Recommended)

1. **Go to Service Quotas**: https://console.aws.amazon.com/servicequotas/
2. **Click "AWS services"** → Search for **"SageMaker"**
3. **Click "Amazon SageMaker"**
4. **Search for**: `ml.g4dn.xlarge JupyterLab`
5. **Find**: "Studio JupyterLab Apps running on ml.g4dn.xlarge instances"
6. **Click on it** → **"Request quota increase"**
7. **Enter new value**: `1`
8. **Click "Request"**

### 2.2 Via AWS CLI (Alternative)

```bash
aws service-quotas request-service-quota-increase \
  --service-code sagemaker \
  --quota-code L-39F81BFB \
  --desired-value 1 \
  --region us-east-1 \
  --profile admin-user
```

### 2.3 Check Request Status

```bash
aws service-quotas list-requested-service-quota-change-history \
  --service-code sagemaker \
  --region us-east-1 \
  --profile admin-user \
  --output table
```

**Look for status**: `PENDING` → `APPROVED` (usually takes 24-48 hours, but can be instant)

---

## Step 3: Attach SageMaker Execution Role Permissions

### 3.1 Find Your SageMaker Execution Role

```bash
aws iam list-roles \
  --profile admin-user \
  --query 'Roles[?contains(RoleName, `SageMaker-ExecutionRole`)].RoleName' \
  --output table
```

**Example output:**
```
AmazonSageMaker-ExecutionRole-20260427T112445
```

### 3.2 Attach SageMaker Full Access Policy

Replace `<ROLE-NAME>` with your actual role name:

```bash
aws iam attach-role-policy \
  --role-name AmazonSageMaker-ExecutionRole-20260427T112445 \
  --policy-arn arn:aws:iam::aws:policy/AmazonSageMakerFullAccess \
  --profile admin-user
```

---

## Step 4: Enable Remote IDE Access (Kiro)

### 4.1 Create Session Policy JSON File

Create a file named `sagemaker-session-policy.json`:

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

### 4.2 Attach Inline Policy to Execution Role

```bash
aws iam put-role-policy \
  --role-name AmazonSageMaker-ExecutionRole-20260427T112445 \
  --policy-name SageMakerSessionPolicy \
  --policy-document file://sagemaker-session-policy.json \
  --profile admin-user
```

### 4.3 Verify Policies Are Attached

**Check managed policies:**
```bash
aws iam list-attached-role-policies \
  --role-name AmazonSageMaker-ExecutionRole-20260427T112445 \
  --profile admin-user
```

**Check inline policies:**
```bash
aws iam list-role-policies \
  --role-name AmazonSageMaker-ExecutionRole-20260427T112445 \
  --profile admin-user
```

**Expected output should include:**
- Managed: `AmazonSageMakerFullAccess`
- Inline: `SageMakerSessionPolicy`

---

## Step 5: Access SageMaker Studio

### 5.1 List Available Domains

```bash
aws sagemaker list-domains \
  --region us-east-1 \
  --profile admin-user \
  --output table
```

### 5.2 Launch Studio

1. **Go to AWS Console** → **SageMaker** → **Studio**
2. **Select your domain**
3. **Click "Launch"** → **"Studio"**
4. **Create a new space** or select existing one
5. **Select instance**: `ml.g4dn.xlarge` (now available!)
6. **Start the app** (takes 2-3 minutes)

---

## 📋 Summary of Policies Attached

### Admin User Policies
- ✅ `AdministratorAccess` - Full AWS access

### SageMaker Execution Role Policies
- ✅ `AmazonSageMakerFullAccess` (Managed)
- ✅ `SageMakerSessionPolicy` (Inline - for remote IDE access)

---

## 🔍 Troubleshooting

### Issue: "Access Denied" when attaching policies

**Solution:** Make sure you're using the `admin-user` profile:
```bash
aws sts get-caller-identity --profile admin-user
```

### Issue: "Remote access denied" in SageMaker Studio

**Solution:** Verify the inline policy is attached:
```bash
aws iam get-role-policy \
  --role-name AmazonSageMaker-ExecutionRole-20260427T112445 \
  --policy-name SageMakerSessionPolicy \
  --profile admin-user
```

### Issue: Quota request still pending

**Solution:** Check status:
```bash
aws service-quotas list-requested-service-quota-change-history \
  --service-code sagemaker \
  --region us-east-1 \
  --profile admin-user
```

If pending for >48 hours, contact AWS Support.

---

## 🎯 Quick Reference Commands

### Check your identity
```bash
aws sts get-caller-identity --profile admin-user
```

### List SageMaker domains
```bash
aws sagemaker list-domains --region us-east-1 --profile admin-user
```

### Check quota status
```bash
aws service-quotas get-service-quota \
  --service-code sagemaker \
  --quota-code L-39F81BFB \
  --region us-east-1 \
  --profile admin-user
```

### List S3 buckets
```bash
aws s3 ls --profile admin-user
```

---

## 📁 Required Files

### sagemaker-session-policy.json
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

## ✅ Verification Checklist

Before proceeding to fine-tuning:

- [ ] Admin user created with AdministratorAccess
- [ ] AWS CLI profile configured (`admin-user`)
- [ ] Service quota approved for ml.g4dn.xlarge
- [ ] SageMaker execution role has AmazonSageMakerFullAccess
- [ ] Inline policy (SageMakerSessionPolicy) attached
- [ ] Can access SageMaker Studio
- [ ] Can create JupyterLab app on ml.g4dn.xlarge

---

## 🚀 Next Steps

Once all permissions are set up:

1. **Upload your notebooks** to SageMaker Studio
2. **Install dependencies**: `!pip install -r requirements.txt`
3. **Run fine-tuning notebook** from top to bottom
4. **Deploy model** to SageMaker endpoint
5. **Test inference** with sample questions

---

**Setup Complete!** 🎉

You now have:
- ✅ Admin user with full AWS access
- ✅ GPU instance quota approved
- ✅ SageMaker Studio access configured
- ✅ Remote IDE access enabled

Ready to start fine-tuning your LLM!
