# IAM — roles, policies, and permission patterns (GenAI repo)

_Central index for JSON/text policies scattered across projects._  
_See also: [documentation hub](./README.md) · [lambda](./lambda.md) · [cloudformation](./cloudformation.md)_

This repository ships **example IAM artifacts** (not a single unified role). Treat them as templates and tighten ARNs to your account.

---

## Policy artifacts by path

| File | Services / actions highlighted |
|------|-------------------------------|
| `cross_region_textract/iam-policy.json` | Textract (`AnalyzeExpense`, `AnalyzeDocument` with region condition), Bedrock `InvokeModel`, S3 object/bucket access, DynamoDB on `invoices`, CloudWatch Logs |
| `FineTune&DeployApplication/sagemaker-session-policy.json` | SageMaker / Studio session patterns |
| `Secured_Scalable_Storage/Replication_Policies_S3/*.json` | S3 replication trust + permissions |
| `Secured_Scalable_Storage/Permissions/*.json` | Bucket policies (CORS, public read scenarios—use carefully) |
| `Transcribe/Create inline policy` | Inline snippet for Transcribe stack role wiring |
| `FineTune&DeployApplication/LambdaFunctions_API_GW/generative-ai-Rest-api-prod-swagger-apigateway.json` | API Gateway export (includes method/auth wiring — review in console/IaC) |

CloudFormation stack `Transcribe/transcribe-two-trigger-stack.yaml` defines **managed policy statements** inline for Lambda execution role (S3 + Transcribe + `PassRole`).

---

## Permission flow diagrams

### Invoice Lambda (Textract + Bedrock + DynamoDB + S3)

```mermaid
flowchart LR
  R[Lambda execution role]
  TX[Textract]
  BK[Bedrock]
  D[DynamoDB]
  S[S3]

  R --> TX
  R --> BK
  R --> D
  R --> S
```

### Transcribe trigger Lambdas

```mermaid
flowchart LR
  R[Lambda execution role]
  TR[Transcribe]
  S[S3]
  IAM[PassRole to Transcribe]

  R --> TR
  R --> S
  R --> IAM
```

---

## Practices

- Replace **wildcard** Bedrock ARNs in examples with the exact foundation-model or inference-profile ARNs your org allows.
- For Transcribe Call Analytics, ensure **data access role** trust policy allows **`transcribe.amazonaws.com`**.
- Prefer **least privilege** on S3 prefixes rather than entire buckets where templates show patterns (`*` buckets).
