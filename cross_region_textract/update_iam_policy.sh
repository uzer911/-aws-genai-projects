#!/bin/bash

# Update IAM policy for Lambda function

set -e

ROLE_NAME="invoice-processor-role"
POLICY_NAME="invoice-processor-role-policy"

echo "========================================="
echo "Updating IAM Policy"
echo "========================================="
echo "Role: ${ROLE_NAME}"
echo "Policy: ${POLICY_NAME}"
echo ""

echo "Step 1: Updating IAM role policy..."
aws iam put-role-policy \
    --role-name ${ROLE_NAME} \
    --policy-name ${POLICY_NAME} \
    --policy-document file://iam-policy.json

echo "✅ Policy updated successfully!"

echo ""
echo "Step 2: Verifying policy..."
aws iam get-role-policy \
    --role-name ${ROLE_NAME} \
    --policy-name ${POLICY_NAME} \
    --query 'PolicyDocument.Statement[*].{Sid:Sid,Actions:Action,Resources:Resource}' \
    --output table

echo ""
echo "========================================="
echo "✅ IAM Policy Updated!"
echo "========================================="
echo ""
echo "Key changes:"
echo "  ✅ Fixed S3 bucket pattern: invoice-uploads-* (was *-invoice-uploads)"
echo "  ✅ Added textract-output-* bucket access"
echo "  ✅ Fixed Bedrock model ARN"
echo "  ✅ Added S3 ListBucket permission"
echo ""
echo "📝 Next steps:"
echo "  1. Wait 10 seconds for IAM changes to propagate"
echo "  2. Test Lambda again:"
echo "     ./test_lambda.sh"
echo ""
echo "  3. Or upload a new file:"
echo "     aws s3 cp invoices/invoice_3.png s3://invoice-uploads-347152105990/"
echo ""
echo "========================================="
