# AWS CloudFormation (GenAI repo)

_Infrastructure-as-code artifacts — primarily the Transcribe stack._  
_See also: [documentation hub](./README.md) · [transcribe](./transcribe.md) · [lambda](./lambda.md) · [iam](./iam.md)_

---

## Primary template

**`Transcribe/transcribe-two-trigger-stack.yaml`**

Delivers:

- **IAM role** + **managed policy** for Lambda execution (S3 read/write on configured bucket, Transcribe job APIs, `PassRole` for Call Analytics data-access role).
- **Two Lambda functions** with **inline** Python (`ZipFile`) — standard transcription + Call Analytics triggers.
- **Custom resource Lambdas**:
  - **`CreateS3FoldersFunction`** — seeds prefix markers (`input/`, `output/`, `analytics/`).
  - **`BucketNotificationManagerFunction`** — **merges** new S3 event configurations with existing bucket notifications (avoids destructive overwrite).
- **`AWS::Lambda::Permission`** resources allowing **S3** to invoke both trigger Lambdas.
- **Outputs** — Lambda ARNs for wiring verification.

---

## Architecture — IaC layering

```mermaid
flowchart TB
  subgraph Stack["CloudFormation stack"]
    R[IAM Role + Policy]
    L1[Lambda Transcribe standard]
    L2[Lambda Call Analytics]
    CF[Custom CreateS3Folders]
    BM[Custom BucketNotificationManager]
  end

  B[(Parameter: Existing S3 bucket)]

  R --> L1
  R --> L2
  R --> CF
  R --> BM

  CF --> B
  BM --> B
  B --> L1
  B --> L2
```

---

## Operational strengths

- **Notification merge:** safer on shared buckets than naive `PutBucketNotificationConfiguration` replacements.
- **Explicit suffix filters:** separate notification IDs per audio extension on standard path (see template — `.mp3`, `.mp4`, `.wav`, etc.).

---

## Contrast with Textract projects

Textract pipelines ship **shell + README** deployment narratives rather than a single CloudFormation template — see [textract.md](./textract.md).

---

## Extension ideas (documentation-only)

If you later unify IaC, consider extracting inline Lambda code to **`AWS::Serverless::Function`** or S3-based deployment packages for readability — not required by current repo layout.
