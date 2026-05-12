# AWS Lambda (GenAI repo)

_Patterns and entry points for serverless functions in this workspace._  
_See also: [documentation hub](./README.md) · [textract](./textract.md) · [transcribe](./transcribe.md) · [api-gateway](./api-gateway.md) · [bedrock](./bedrock.md)_

---

## Functions by role

| Role | Path / artifact | Trigger | Calls |
|------|------------------|---------|--------|
| Invoice processing (Textract + Bedrock + DynamoDB + S3 text) | `cross_region_textract/lambda_function.py` (+ `lambda_function_eu-north-1.py`) | **S3** `ObjectCreated` (configure per deploy) | Textract, Bedrock Runtime, DynamoDB, S3 |
| Invoice processing (single-region variant) | `Trigger_OCR_Function_FM_NoSQL/lambda_function.py` | **S3** | Same pattern |
| Local / dev harness | `Trigger_OCR_Function_FM_NoSQL/test_local.py` | Manual | Testing helpers |
| SageMaker proxy | `FineTune&DeployApplication/LambdaFunctions_API_GW/lambda_function.py` | **API Gateway** HTTP | SageMaker Runtime `invoke_endpoint` |
| Transcribe triggers | Inline in `Transcribe/transcribe-two-trigger-stack.yaml` | **S3** prefixes / suffixes | Transcribe jobs |
| Bucket notification manager | Inline custom resource in same YAML | CloudFormation | `s3:PutBucketNotificationConfiguration` |
| Create “folder” markers | Inline custom resource in same YAML | CloudFormation | `s3:PutObject` for prefix keys |

---

## Shared patterns (invoice Lambdas)

```mermaid
flowchart TB
  E[S3 event]
  H[lambda_handler]
  V[Validate extension / skip processed-text]
  TX[Textract analyze_expense]
  P[parse_invoice_data]
  BK[enhance_with_bedrock optional]
  DB[DynamoDB put_item]
  S3w[S3 save .txt fallbacks]

  E --> H --> V --> TX --> P --> BK --> DB
  P --> S3w
```

- **Idempotency / loops:** Skip keys under `processed-text/` when writing artifacts back to the same bucket namespace.
- **Resilience:** Bedrock wrapped in `try/except`; DynamoDB write can proceed with an error string in `llm_analysis`.
- **Rate control:** `RateLimiter` + `invoke_model_with_retry` for Bedrock.

---

## Deployment artifacts

Shell helpers under `cross_region_textract/` (`deploy.sh`, `fix_s3_trigger.sh`, `test_lambda.sh`, etc.) automate packaging and wiring — details stay in project READMEs; this doc stays **cross-cutting**.

---

## When to read other docs

- **IAM + permissions:** [iam.md](./iam.md)
- **S3 triggers & outputs:** [s3.md](./s3.md)
- **API Gateway mapping:** [api-gateway.md](./api-gateway.md)
