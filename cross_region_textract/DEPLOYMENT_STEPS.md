# Steps Required to Perform Textract on S3 Bucket Files

## Overview
This guide walks you through deploying a cross-region Lambda function that automatically processes invoices uploaded to S3 using Amazon Textract and Amazon Bedrock.

## Architecture
- **Lambda Region**: eu-central-1 (Frankfurt)
- **Textract Region**: eu-central-1 (Frankfurt) - where Textract service is available
- **Bedrock Region**: eu-north-1 (Stockholm) - where Bedrock quota is available
- **S3 & DynamoDB**: eu-central-1 (Frankfurt)

## Prerequisites

### 1. AWS CLI Configuration
```bash
# Verify AWS CLI is configured with default profile
aws configure list

# Should show your credentials
# Account ID: 347152105990
# User: smartdocs-dev
```

### 2. Required AWS Services Access
- ✅ Amazon Textract (eu-central-1)
- ✅ Amazon Bedrock - Nova Micro model (eu-north-1) - **Already verified!**
- ✅ AWS Lambda
- ✅ Amazon S3
- ✅ Amazon DynamoDB
- ✅ IAM (for role creation)

### 3. Enable Bedrock Model Access
Since you already have access to `amazon.nova-micro-v1:0` in us-east-1, verify it's also enabled in eu-north-1:

```bash
# Check Bedrock model access in Stockholm region
aws bedrock list-foundation-models \
    --region eu-north-1 \
    --by-provider Amazon \
    --query 'modelSummaries[?contains(modelId, `nova-micro`)].{ModelId:modelId,Status:modelLifecycle.status}'
```

If not enabled:
1. Go to AWS Console → Amazon Bedrock
2. Switch region to **eu-north-1 (Stockholm)**
3. Navigate to **Model access**
4. Request access to **Amazon Nova Micro**

---

## Deployment Steps

### Step 1: Navigate to Project Directory
```bash
cd ~/Downloads/GenAI/cross_region_textract
```

### Step 2: Verify Required Files
```bash
ls -la
# Should see:
# - lambda_function_eu-north-1.py (or lambda_function.py)
# - deploy.sh
# - iam-policy.json
```

### Step 3: Review IAM Policy
```bash
cat iam-policy.json
```
Ensure the policy includes permissions for:
- S3 (read/write)
- Textract (analyze_expense)
- Bedrock (invoke_model)
- DynamoDB (put_item)
- CloudWatch Logs

### Step 4: Make Deploy Script Executable
```bash
chmod +x deploy.sh
```

### Step 5: Review Deployment Configuration
Open `deploy.sh` and verify these settings:
```bash
LAMBDA_REGION="eu-central-1"      # Where Lambda runs
TEXTRACT_REGION="eu-central-1"    # Where Textract is available
BEDROCK_REGION="eu-north-1"       # Where Bedrock quota exists
```

### Step 6: Run Deployment Script
```bash
./deploy.sh
```

This script will automatically:
1. ✅ Create DynamoDB table `invoices`
2. ✅ Create S3 buckets:
   - `invoice-uploads-{ACCOUNT_ID}` (source bucket)
   - `textract-output-{ACCOUNT_ID}` (processed text output)
3. ✅ Create IAM role with necessary permissions
4. ✅ Package and deploy Lambda function
5. ✅ Configure S3 event trigger for `.pdf` files

### Step 7: Verify Deployment
```bash
# Check Lambda function
aws lambda get-function \
    --function-name invoice-processor \
    --region eu-central-1

# Check DynamoDB table
aws dynamodb describe-table \
    --table-name invoices \
    --region eu-central-1

# List S3 buckets
aws s3 ls | grep -E "invoice-uploads|textract-output"
```

---

## Testing the Setup

### Test 1: Upload a Sample Invoice
```bash
# Upload a PDF invoice to trigger processing
aws s3 cp sample-invoice.pdf s3://invoice-uploads-347152105990/

# Or use any PDF file
aws s3 cp /path/to/your/invoice.pdf s3://invoice-uploads-347152105990/
```

### Test 2: Monitor Lambda Execution
```bash
# Watch Lambda logs in real-time
aws logs tail /aws/lambda/invoice-processor --follow --region eu-central-1
```

### Test 3: Check DynamoDB Results
```bash
# Scan DynamoDB table for processed invoices
aws dynamodb scan \
    --table-name invoices \
    --region eu-central-1 \
    --output json
```

### Test 4: Verify Extracted Text in S3
```bash
# List processed text files
aws s3 ls s3://textract-output-347152105990/

# Download and view extracted text
aws s3 cp s3://textract-output-347152105990/sample-invoice.txt -
```

---

## How It Works

### Workflow
1. **Upload**: User uploads PDF invoice to S3 bucket `invoice-uploads-{ACCOUNT_ID}`
2. **Trigger**: S3 event notification triggers Lambda function
3. **Textract**: Lambda calls Textract (eu-central-1) to extract invoice data
4. **Parse**: Lambda parses Textract response for:
   - Invoice ID
   - Due date
   - Receipt date
   - Total amount
   - Line items
5. **Bedrock Analysis**: Lambda calls Bedrock Nova Micro (eu-north-1) to:
   - Check for inconsistencies
   - Identify unusual charges
6. **Store**: Lambda saves results to:
   - DynamoDB table (structured data)
   - S3 bucket (extracted text)

### Supported File Formats
- ✅ PDF (.pdf)
- ✅ PNG (.png)
- ✅ JPEG (.jpg, .jpeg)
- ✅ TIFF (.tiff, .tif)

---

## Troubleshooting

### Issue 1: Lambda Timeout
**Error**: Task timed out after 300 seconds
**Solution**: Increase Lambda timeout
```bash
aws lambda update-function-configuration \
    --function-name invoice-processor \
    --timeout 600 \
    --region eu-central-1
```

### Issue 2: Bedrock Throttling
**Error**: ThrottlingException
**Solution**: The Lambda includes automatic retry with exponential backoff. If persistent:
- Check Bedrock quota in eu-north-1
- Adjust `RateLimiter` max_requests_per_minute in Lambda code

### Issue 3: Textract Access Denied
**Error**: AccessDeniedException when calling Textract
**Solution**: Verify IAM role has `textract:AnalyzeExpense` permission
```bash
aws iam get-role-policy \
    --role-name invoice-processor-role \
    --policy-name invoice-processor-role-policy
```

### Issue 4: S3 Bucket Not Found
**Error**: NoSuchBucket
**Solution**: Verify bucket names match your account ID
```bash
# Check your account ID
aws sts get-caller-identity --query Account --output text

# List your buckets
aws s3 ls
```

### Issue 5: DynamoDB Write Error
**Error**: ResourceNotFoundException
**Solution**: Verify table exists in correct region
```bash
aws dynamodb describe-table \
    --table-name invoices \
    --region eu-central-1
```

---

## Cost Considerations

### Estimated Costs (per 1000 invoices)
- **Textract**: ~$1.50 (AnalyzeExpense API)
- **Bedrock**: ~$0.15 (Nova Micro - 1000 tokens per invoice)
- **Lambda**: ~$0.20 (512MB, 30s avg execution)
- **S3**: ~$0.02 (storage + requests)
- **DynamoDB**: ~$0.25 (on-demand pricing)

**Total**: ~$2.12 per 1000 invoices

### Cost Optimization Tips
1. Use S3 Lifecycle policies to archive old invoices
2. Enable DynamoDB auto-scaling if using provisioned capacity
3. Adjust Lambda memory based on actual usage
4. Use Bedrock's cheaper models if analysis is simple

---

## Monitoring & Maintenance

### CloudWatch Metrics to Monitor
```bash
# Lambda invocations
aws cloudwatch get-metric-statistics \
    --namespace AWS/Lambda \
    --metric-name Invocations \
    --dimensions Name=FunctionName,Value=invoice-processor \
    --start-time 2026-05-12T00:00:00Z \
    --end-time 2026-05-12T23:59:59Z \
    --period 3600 \
    --statistics Sum \
    --region eu-central-1

# Lambda errors
aws cloudwatch get-metric-statistics \
    --namespace AWS/Lambda \
    --metric-name Errors \
    --dimensions Name=FunctionName,Value=invoice-processor \
    --start-time 2026-05-12T00:00:00Z \
    --end-time 2026-05-12T23:59:59Z \
    --period 3600 \
    --statistics Sum \
    --region eu-central-1
```

### Set Up CloudWatch Alarms
```bash
# Create alarm for Lambda errors
aws cloudwatch put-metric-alarm \
    --alarm-name invoice-processor-errors \
    --alarm-description "Alert when Lambda function errors" \
    --metric-name Errors \
    --namespace AWS/Lambda \
    --statistic Sum \
    --period 300 \
    --threshold 5 \
    --comparison-operator GreaterThanThreshold \
    --evaluation-periods 1 \
    --dimensions Name=FunctionName,Value=invoice-processor \
    --region eu-central-1
```

---

## Cleanup (Optional)

To remove all resources:

```bash
# Delete Lambda function
aws lambda delete-function \
    --function-name invoice-processor \
    --region eu-central-1

# Delete S3 buckets (must be empty first)
aws s3 rb s3://invoice-uploads-347152105990 --force
aws s3 rb s3://textract-output-347152105990 --force

# Delete DynamoDB table
aws dynamodb delete-table \
    --table-name invoices \
    --region eu-central-1

# Delete IAM role and policy
aws iam delete-role-policy \
    --role-name invoice-processor-role \
    --policy-name invoice-processor-role-policy

aws iam delete-role \
    --role-name invoice-processor-role
```

---

## Next Steps

1. ✅ **Deploy the solution** using the steps above
2. 📄 **Test with sample invoices** to verify functionality
3. 🔍 **Review extracted data** in DynamoDB
4. 🤖 **Analyze Bedrock insights** for invoice anomalies
5. 📊 **Set up monitoring** with CloudWatch dashboards
6. 🔄 **Integrate with your application** via DynamoDB or API Gateway

---

## Support & Resources

- **AWS Textract Documentation**: https://docs.aws.amazon.com/textract/
- **AWS Bedrock Documentation**: https://docs.aws.amazon.com/bedrock/
- **Lambda Best Practices**: https://docs.aws.amazon.com/lambda/latest/dg/best-practices.html

---

## Summary

You now have a fully automated invoice processing pipeline that:
- ✅ Automatically processes invoices uploaded to S3
- ✅ Extracts structured data using Textract
- ✅ Analyzes invoices for anomalies using Bedrock AI
- ✅ Stores results in DynamoDB for easy querying
- ✅ Handles cross-region service calls efficiently
- ✅ Includes retry logic and error handling

**Ready to deploy? Run `./deploy.sh` to get started!**
