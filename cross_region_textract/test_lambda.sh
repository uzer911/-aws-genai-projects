#!/bin/bash

# Test Lambda function by manually invoking it

set -e

FUNCTION_NAME="invoice-processor"
LAMBDA_REGION="eu-central-1"

echo "========================================="
echo "Testing Lambda Function Manually"
echo "========================================="
echo ""

# Create test event payload
cat > /tmp/test-event.json <<'EOF'
{
  "Records": [
    {
      "eventVersion": "2.1",
      "eventSource": "aws:s3",
      "awsRegion": "eu-central-1",
      "eventTime": "2026-05-12T14:30:00.000Z",
      "eventName": "ObjectCreated:Put",
      "s3": {
        "s3SchemaVersion": "1.0",
        "configurationId": "InvoiceProcessorTriggerPNG",
        "bucket": {
          "name": "invoice-uploads-347152105990",
          "arn": "arn:aws:s3:::invoice-uploads-347152105990"
        },
        "object": {
          "key": "invoice_3.png",
          "size": 370196
        }
      }
    }
  ]
}
EOF

echo "Step 1: Invoking Lambda function..."
echo ""

# Invoke Lambda
aws lambda invoke \
    --function-name ${FUNCTION_NAME} \
    --region ${LAMBDA_REGION} \
    --cli-binary-format raw-in-base64-out \
    --payload file:///tmp/test-event.json \
    /tmp/response.json

echo ""
echo "Step 2: Lambda Response:"
echo "========================================="
cat /tmp/response.json | jq '.' 2>/dev/null || cat /tmp/response.json
echo ""
echo "========================================="

# Check for errors in response
if grep -q "errorMessage" /tmp/response.json 2>/dev/null; then
    echo ""
    echo "❌ Lambda execution failed!"
    echo ""
    echo "Error details:"
    cat /tmp/response.json | jq '.errorMessage, .errorType, .stackTrace' 2>/dev/null || cat /tmp/response.json
else
    echo ""
    echo "✅ Lambda executed successfully!"
fi

# Now check CloudWatch logs
echo ""
echo "Step 3: Checking CloudWatch Logs..."
echo "========================================="

sleep 3  # Wait for logs to be available

LOG_GROUP="/aws/lambda/${FUNCTION_NAME}"

if aws logs describe-log-groups --log-group-name-prefix ${LOG_GROUP} --region ${LAMBDA_REGION} 2>/dev/null | grep -q ${LOG_GROUP}; then
    echo "✅ Log group created: ${LOG_GROUP}"
    echo ""
    echo "Recent logs:"
    echo "---"
    
    # Get the latest log stream
    LATEST_STREAM=$(aws logs describe-log-streams \
        --log-group-name ${LOG_GROUP} \
        --order-by LastEventTime \
        --descending \
        --max-items 1 \
        --region ${LAMBDA_REGION} \
        --query 'logStreams[0].logStreamName' \
        --output text 2>/dev/null)
    
    if [ "$LATEST_STREAM" != "None" ] && [ -n "$LATEST_STREAM" ]; then
        aws logs get-log-events \
            --log-group-name ${LOG_GROUP} \
            --log-stream-name "${LATEST_STREAM}" \
            --limit 50 \
            --region ${LAMBDA_REGION} \
            --query 'events[*].message' \
            --output text
    fi
else
    echo "⚠️  Log group still doesn't exist"
fi

echo ""
echo "========================================="
echo "Test Complete"
echo "========================================="
echo ""
echo "📝 Next steps:"
echo "  1. If successful, the S3 trigger should now work automatically"
echo "  2. Upload a new file to test:"
echo "     aws s3 cp your-invoice.png s3://invoice-uploads-347152105990/"
echo ""
echo "  3. Monitor logs in real-time:"
echo "     aws logs tail ${LOG_GROUP} --follow --region ${LAMBDA_REGION}"
echo ""

# Cleanup
rm -f /tmp/test-event.json /tmp/response.json
