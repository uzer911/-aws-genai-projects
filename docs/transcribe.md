# Amazon Transcribe (GenAI repo)

_Service-centric doc — speech-to-text and Call Analytics patterns._  
_See also: [documentation hub](./README.md) · [cloudformation](./cloudformation.md) · [iam](./iam.md)_

Amazon Transcribe appears in **`Transcribe/`** as **asynchronous jobs** triggered by **S3 object creation**. Two Lambdas cover:

1. **Standard transcription** — `start_transcription_job` with **`IdentifyLanguage=True`**, output JSON under an output prefix (default `output/results/`).
2. **Call Analytics** — `start_call_analytics_job`, stereo **CUSTOMER / AGENT** channels, output under `output/results/analytics/`, requires **`DataAccessRoleArn`**.

---

## Where it lives in this repo

| Artifact | Role |
|----------|------|
| `Transcribe/transcribe-two-trigger-stack.yaml` | CloudFormation: IAM role/managed policy, both Lambdas (inline Python), **custom resources** for folders + merged bucket notifications, Lambda permissions, outputs |
| `Transcribe/TranscribeFunction` | Standalone Python reference for standard transcription trigger |
| `Transcribe/TranscribeAnalyticsFunction` | Standalone Python reference for Call Analytics (**hard-coded** `DATA_ACCESS_ROLE` ARN — prefer stack/env-based pattern from YAML) |
| `Transcribe/Create inline policy` | IAM snippet for Transcribe-related access |
| `Transcribe/Test_Sniffet` | Test notes (filename as in repo) |
| `Transcribe/ReadersAreTheLeaders` | Ancillary notes |

---

## Behavioral summary

- **Existing bucket:** Stack parameter `ExistingBucketName` — notifications attach to a bucket you already use.
- **Prefixes:** Defaults — standard input `input/`, analytics input `analytics/` (both configurable via parameters).
- **Standard Lambda:** Filters by prefix + suffix (CloudFormation wires separate rules for extensions such as `.mp3`, `.mp4`, `.wav`).
- **Analytics Lambda:** Only processes keys starting with `analytics/` (matches standalone script pattern).

---

## Architecture — stack components

```mermaid
flowchart TB
  subgraph CFN["CloudFormation stack"]
    CM[Custom: BucketNotificationManager]
    CF[Custom: CreateS3Folders]
    LT[Lambda Standard Transcribe]
    LA[Lambda Call Analytics]
  end

  B[(Existing S3 bucket)]

  CF -->|Create marker objects| B
  CM -->|put_bucket_notification merged| B

  B -->|prefix input/ + audio suffix| LT
  B -->|prefix analytics/| LA

  LT --> TR1[(Transcribe TranscriptionJob)]
  LA --> TR2[(Transcribe CallAnalyticsJob)]

  TR1 -->|writes JSON| B
  TR2 -->|writes results| B

  LA -->|DataAccessRoleArn| IAM[Transcribe service-access role]
```

---

## Sequence — standard transcription

```mermaid
sequenceDiagram
  participant Client
  participant S3 as S3 input/…
  participant Lambda as transcribe-trigger Lambda
  participant T as Amazon Transcribe

  Client->>S3: PUT audio (.mp3/.mp4/.wav…)
  S3->>Lambda: s3:ObjectCreated
  Lambda->>T: StartTranscriptionJob (IdentifyLanguage=True)
  T->>S3: Output JSON under output/results/
```

---

## Sequence — Call Analytics

```mermaid
sequenceDiagram
  participant Client
  participant S3 as S3 analytics/…
  participant Lambda as transcribe-analytics-trigger
  participant T as Amazon Transcribe Call Analytics
  participant R as IAM DataAccessRole

  Client->>S3: PUT stereo call media
  S3->>Lambda: s3:ObjectCreated
  Lambda->>T: StartCallAnalyticsJob + ChannelDefinitions
  T->>R: assume role (service pattern)
  T->>S3: results under output/results/analytics/
```

---

## Operational notes

- **Conflict handling:** Standard Lambda catches `ConflictException` when a job name already exists (idempotent-ish behavior).
- **IAM:** Call Analytics needs **`iam:PassRole`** for the data-access role (defined in the stack policy). See [iam.md](./iam.md).
- **Notification merge:** The custom resource avoids wiping unrelated bucket notification configs — detailed in [cloudformation.md](./cloudformation.md).

---

## Doc boundary

**Textract** (documents/PDFs/images) is **not** Transcribe — see [textract.md](./textract.md).
