#!/bin/bash

# Fix S3 trigger to accept all supported file formats (PDF, PNG, JPG, JPEG, TIFF)

set -e

AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
LAMBDA_REGION="eu-central-1"
FUNCTION_NAME="invoice-processor"
S3_INVOICE_BUCKET="invoice-uploads-${AWS_ACCOUNT_ID}"
LAMBDA_ARN="arn:aws:lambda:${LAMBDA_REGION}:${AWS_ACCOUNT_ID}:function:${FUNCTION_NAME}"

echo "========================================="
echo "Fixing S3 Trigger Configuration"
echo "========================================="
echo "Bucket: ${S3_INVOICE_BUCKET}"
echo "Lambda: ${FUNCTION_NAME}"
echo ""

# Remove existing notification configuration
echo "Step 1: Removing old S3 trigger configuration..."
aws s3api put-bucket-notification-configuration \
    --bucket ${S3_INVOICE_BUCKET} \
    --notification-configuration '{}'

echo "✅ Old configuration removed"

# Create new notification configuration for all supported file types
echo ""
echo "Step 2: Creating new S3 trigger for all supported formats..."
cat > /tmp/s3-notification-all-formats.json <<EOF
{
  "LambdaFunctionConfigurations": [
    {
      "Id": "InvoiceProcessorTrigger",
      "LambdaFunctionArn": "${LAMBDA_ARN}",
      "Events": ["s3:ObjectCreated:*"],
      "Filter": {
        "Key": {
          "FilterRules": [
            {
              "Name": "suffix",
              "Value": ".pdf"
            }
          ]
        }
      }
    },
    {
      "Id": "InvoiceProcessorTriggerPNG",
      "LambdaFunctionArn": "${LAMBDA_ARN}",
      "Events": ["s3:ObjectCreated:*"],
      "Filter": {
        "Key": {
          "FilterRules": [
            {
              "Name": "suffix",
              "Value": ".png"
            }
          ]
        }
      }
    },
    {
      "Id": "InvoiceProcessorTriggerJPG",
      "LambdaFunctionArn": "${LAMBDA_ARN}",
      "Events": ["s3:ObjectCreated:*"],
      "Filter": {
        "Key": {
          "FilterRules": [
            {
              "Name": "suffix",
              "Value": ".jpg"
            }
          ]
        }
      }
    },
    {
      "Id": "InvoiceProcessorTriggerJPEG",
      "LambdaFunctionArn": "${LAMBDA_ARN}",
      "Events": ["s3:ObjectCreated:*"],
      "Filter": {
        "Key": {
          "FilterRules": [
            {
              "Name": "suffix",
              "Value": ".jpeg"
            }
          ]
        }
      }
    },
    {
      "Id": "InvoiceProcessorTriggerTIFF",
      "LambdaFunctionArn": "${LAMBDA_ARN}",
      "Events": ["s3:ObjectCreated:*"],
      "Filter": {
        "Key": {
          "FilterRules": [
            {
              "Name": "suffix",
              "Value": ".tiff"
            }
          ]
        }
      }
    },
    {
      "Id": "InvoiceProcessorTriggerTIF",
      "LambdaFunctionArn": "${LAMBDA_ARN}",
      "Events": ["s3:ObjectCreated:*"],
      "Filter": {
        "Key": {
          "FilterRules": [
            {
              "Name": "suffix",
              "Value": ".tif"
            }
          ]
        }
      }
    }
  ]
}
EOF

aws s3api put-bucket-notification-configuration \
    --bucket ${S3_INVOICE_BUCKET} \
    --notification-configuration file:///tmp/s3-notification-all-formats.json

echo "✅ New configuration applied"

# Verify configuration
echo ""
echo "Step 3: Verifying new configuration..."
aws s3api get-bucket-notification-configuration \
    --bucket ${S3_INVOICE_BUCKET} \
    --query 'LambdaFunctionConfigurations[*].{Id:Id,Events:Events,Filter:Filter}' \
    --output table

echo ""
echo "========================================="
echo "✅ S3 Trigger Fixed!"
echo "========================================="
echo ""
echo "Supported file formats:"
echo "  ✅ .pdf"
echo "  ✅ .png"
echo "  ✅ .jpg"
echo "  ✅ .jpeg"
echo "  ✅ .tiff"
echo "  ✅ .tif"
echo ""
echo "📝 Next steps:"
echo "  1. Re-upload your file to trigger processing:"
echo "     aws s3 cp invoices/invoice_3.png s3://${S3_INVOICE_BUCKET}/ --metadata-directive REPLACE"
echo ""
echo "  2. Or upload a new file:"
echo "     aws s3 cp your-invoice.png s3://${S3_INVOICE_BUCKET}/"
echo ""
echo "  3. Monitor logs (wait 10-15 seconds after upload):"
echo "     aws logs tail /aws/lambda/${FUNCTION_NAME} --follow --region ${LAMBDA_REGION}"
echo ""
echo "========================================="

# Cleanup
rm -f /tmp/s3-notification-all-formats.json
