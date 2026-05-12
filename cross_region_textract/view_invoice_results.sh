#!/bin/bash

# Script to view processed invoice results in a formatted way

set -e

DYNAMODB_TABLE="invoices"
REGION="eu-central-1"

echo "╔════════════════════════════════════════════════════════════════════════════╗"
echo "║                    INVOICE PROCESSING RESULTS                              ║"
echo "╚════════════════════════════════════════════════════════════════════════════╝"
echo ""

# Get all invoices from DynamoDB
INVOICES=$(aws dynamodb scan \
    --table-name ${DYNAMODB_TABLE} \
    --region ${REGION} \
    --output json)

# Count total invoices
TOTAL_INVOICES=$(echo "$INVOICES" | jq '.Items | length')

echo "📊 Total Invoices Processed: ${TOTAL_INVOICES}"
echo ""
echo "════════════════════════════════════════════════════════════════════════════"
echo ""

# Process each invoice
echo "$INVOICES" | jq -r '.Items[] | 
"┌─────────────────────────────────────────────────────────────────────────────┐
│ INVOICE DETAILS                                                             │
└─────────────────────────────────────────────────────────────────────────────┘

📄 Invoice Number:    \(.invoice_number.S // "N/A")
🆔 Invoice ID:        \(.invoice_id.S // "N/A")
📅 Receipt Date:      \(.receipt_date.S // "N/A")
⏰ Due Date:          \(.due_date.S // "N/A")
💰 Total Amount:      \(.total.S // "N/A")

┌─────────────────────────────────────────────────────────────────────────────┐
│ LINE ITEMS                                                                  │
└─────────────────────────────────────────────────────────────────────────────┘
\(if .line_items.L then (.line_items.L | to_entries | map("  \(.key + 1). \(.value.M.item.S) - \(.value.M.price.S)") | join("\n")) else "  No line items found" end)

┌─────────────────────────────────────────────────────────────────────────────┐
│ 🤖 AI ANALYSIS (Amazon Bedrock)                                            │
└─────────────────────────────────────────────────────────────────────────────┘

\(.llm_analysis.S // "No analysis available")

════════════════════════════════════════════════════════════════════════════
"'

echo ""
echo "╔════════════════════════════════════════════════════════════════════════════╗"
echo "║                           END OF REPORT                                    ║"
echo "╚════════════════════════════════════════════════════════════════════════════╝"
echo ""
echo "💡 Tips:"
echo "   • View specific invoice: aws dynamodb get-item --table-name invoices \\"
echo "       --key '{\"invoice_id\":{\"S\":\"YOUR-INVOICE-ID\"}}' --region ${REGION}"
echo ""
echo "   • View extracted text: aws s3 ls s3://textract-output-347152105990/"
echo ""
echo "   • Upload new invoice: aws s3 cp your-invoice.pdf s3://invoice-uploads-347152105990/"
echo ""
