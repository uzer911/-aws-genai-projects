# Amazon DynamoDB (GenAI repo)

_NoSQL persistence for invoice pipelines._  
_See also: [documentation hub](./README.md) · [textract](./textract.md) · [lambda](./lambda.md) · [iam](./iam.md)_

---

## Current usage

Both Textract invoice Lambdas write to a DynamoDB table named **`invoices`**:

- `cross_region_textract/lambda_function.py`
- `Trigger_OCR_Function_FM_NoSQL/lambda_function.py`

Client initialization follows the Lambda’s region strategy (explicit `lambda_region` vs default boto3 resolution). See [textract.md](./textract.md) §3 for regional differences.

---

## Document shape (from repo README / parser)

Fields produced by parsing + enrichment include:

| Field | Description |
|-------|-------------|
| `invoice_id` | Derived from receipt id when present |
| `invoice_number` | Invoice / receipt identifier |
| `due_date` | Parsed summary field |
| `receipt_date` | Parsed summary field |
| `total` | Parsed summary field |
| `line_items` | List of `{ item, price }` pairs |
| `llm_analysis` | Bedrock-generated commentary or error placeholder |

---

## Write pattern

```mermaid
sequenceDiagram
  participant Lambda
  participant DDB as DynamoDB table invoices

  Lambda->>DDB: PutItem(structured invoice record)
```

`PutItem` is issued after Textract parse (and optional Bedrock enrichment).

---

## IAM

Example actions in `cross_region_textract/iam-policy.json`: `dynamodb:PutItem`, `GetItem`, `UpdateItem` on `table/invoices`. Full matrix: [iam.md](./iam.md).

---

## Design notes (documentation-only)

The repo uses **PUT-centric** writes without demonstrating GSIs, TTL, or conditional writes. If you extend this pattern, document **partition key / sort key** choice in this file when you change the table definition.
