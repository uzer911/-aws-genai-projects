# GenAI repository — documentation hub

This folder holds **service-centric** docs for the `GenAI/` workspace: one primary `.md` per major AWS capability, plus architecture diagrams (Mermaid). Use this page as the **table of contents** and integration map.

## Documentation index

| Doc | AWS focus |
|-----|-----------|
| [README.md](./README.md) (this file) | Cross-service map, learning path pointers |
| [textract.md](./textract.md) | Amazon Textract (invoice OCR / `AnalyzeExpense`) |
| [transcribe.md](./transcribe.md) | Amazon Transcribe (batch transcription + Call Analytics) |
| [bedrock.md](./bedrock.md) | Amazon Bedrock (runtime, Knowledge Bases, Guardrails, related notebooks & tooling) |
| [sagemaker.md](./sagemaker.md) | Amazon SageMaker (fine-tuning LoRA / endpoints / notebooks) |
| [lambda.md](./lambda.md) | AWS Lambda patterns used across projects |
| [api-gateway.md](./api-gateway.md) | Amazon API Gateway + Lambda integration |
| [s3.md](./s3.md) | Amazon S3 (lifecycle, replication, backup, bucket policies) |
| [dynamodb.md](./dynamodb.md) | Amazon DynamoDB (invoice pipeline schema / usage) |
| [emr.md](./emr.md) | Amazon EMR / EMR Serverless (Hive, PySpark, scripts) |
| [iam.md](./iam.md) | IAM policies & roles referenced by repo artifacts |
| [cloudformation.md](./cloudformation.md) | AWS CloudFormation (Transcribe stack & custom resources) |

For the narrated tour of **folders** and prerequisites, see the repo root [README.md](../README.md).

---

## Repository integration map

High-level view of how major flows tie AWS services together inside this repo.

```mermaid
flowchart TB
  subgraph Documents["Document → structured text"]
    S3D[(S3 uploads)]
    LX[Lambda Textract pipelines]
    TX[(Textract)]
    BK[(Bedrock Runtime)]
    DDB[(DynamoDB invoices)]
    S3D --> LX --> TX
    LX --> BK
    LX --> DDB
    LX --> S3D
  end

  subgraph Audio["Audio → transcript"]
    S3A[(S3 prefixes)]
    LT[Lambda triggers]
    TR[(Transcribe)]
    S3A --> LT --> TR --> S3A
  end

  subgraph Models["Foundation models & RAG"]
    SM[(SageMaker endpoint)]
    BRKB[(Bedrock KB / Guardrails)]
    NB[Jupyter notebooks]
    NB --> SM
    NB --> BRKB
  end

  subgraph Infra["Platform patterns"]
    IAM[IAM roles / policies]
    CFN[CloudFormation]
    IAM -.-> LX
    IAM -.-> LT
    CFN -.-> LT
  end
```

---

## Suggested reading order

1. **Textract invoice pipeline:** [textract.md](./textract.md) → [dynamodb.md](./dynamodb.md) → [s3.md](./s3.md) (bucket triggers / outputs).
2. **Speech:** [transcribe.md](./transcribe.md) → [cloudformation.md](./cloudformation.md) → [iam.md](./iam.md).
3. **Bedrock & RAG:** [bedrock.md](./bedrock.md) (notebooks under `RAG_KB_TestQuery_Evaluate_GuardRail/`).
4. **Fine-tuned chat endpoint:** [sagemaker.md](./sagemaker.md) → [lambda.md](./lambda.md) → [api-gateway.md](./api-gateway.md).

---

## Related assets outside `docs/`

- Diagram image (invoice / anomaly concept): `Serverless Invoice Processing & Anomaly Detection Pipeline.jpeg` (repo root).
- **EC2-hosted viz demo:** `RawDataToVisualization/` (`server.py`, `run_on_ec2`) — not split into a separate service doc; scope is a single small app pattern on Amazon EC2.
- Many `.pdf`, `.rtf`, and `.ipynb` files teach concepts but are **not** duplicated here—each service doc links to the relevant paths.
