# Amazon Textract (GenAI repo)

_Service-centric doc — OCR / document extraction patterns in this repository._  
_Related docs: [documentation hub](./README.md) · [Amazon Transcribe](./transcribe.md) · [Amazon Bedrock](./bedrock.md)_

---

## 1. Textract-focused projects

### A. `cross_region_textract/` — cross-region invoice pipeline

**Purpose:** Event-driven **invoice processing** when files land in S3. The Lambda reads the object, calls **Textract `analyze_expense`** (specialized for receipts/invoices), turns the response into structured fields and line-level text, optionally **enriches** with a Bedrock model, persists to **DynamoDB** table `invoices`, and writes a **`.txt`** artifact back to S3 using several **fallback bucket strategies**.

**What makes it “cross-region”:** The code constructs **separate boto3 clients by region**: Textract defaults to `TEXTRACT_REGION` (e.g. `eu-central-1` where `AnalyzeExpense` is available), while **Bedrock Runtime** is created in `BEDROCK_REGION` (e.g. `eu-north-1` for quota / model access). S3 and DynamoDB follow the **Lambda execution region** (`AWS_REGION`). That split is the main operational difference from the single-region OCR folder below.

**Handler flow (logical):**

1. Parse S3 event → `bucket`, `key`.
2. Skip keys under `processed-text/` to avoid feedback loops.
3. Validate extension: `.pdf`, `.png`, `.jpg`, `.jpeg`, `.tiff`, `.tif`.
4. `textract.analyze_expense` with `S3Object` reference.
5. `parse_invoice_data`: summary fields (due date, receipt date, id, total), line items (item + price), and **LINE** blocks for raw text.
6. `enhance_with_bedrock(lines)` — with **RateLimiter** and **invoke_model** retry / backoff; failures still allow Dynamo insert with an error string in `llm_analysis`.
7. `insert_into_db` → DynamoDB `put_item`.
8. `save_text_to_s3` — tries `TEXTRACT_OUTPUT_BUCKET`, then naming pattern `textract-ml-ai-{suffix}`, then other fallbacks per code.

**Key environment variables (from code and README):**

| Variable | Role |
|----------|------|
| `TEXTRACT_REGION` | Region for `boto3.client('textract', region_name=...)` |
| `BEDROCK_REGION` | Region for Bedrock Runtime client |
| `TEXTRACT_OUTPUT_BUCKET` | Preferred destination for extracted `.txt` |
| `AWS_REGION` | Lambda region; used for S3/DynamoDB clients |

**Files (authoritative for this project):**

| File | Role |
|------|------|
| `cross_region_textract/lambda_function.py` | Main implementation: cross-region clients, Textract, Bedrock, DynamoDB, S3 text save. |
| `cross_region_textract/lambda_function_eu-north-1.py` | Deployment-oriented duplicate for Lambda in `eu-north-1` while calling Textract elsewhere. |
| `cross_region_textract/README.md` | Architecture narrative, IAM, env vars, S3 co-location guidance, troubleshooting. |
| `cross_region_textract/TESTING.md` | Step-by-step verification and failure modes. |
| `cross_region_textract/deploy.sh` | Packaging / deploy helper; sets Textract vs Bedrock regions and output bucket. |
| `cross_region_textract/iam-policy.json` | Permissions including `textract:AnalyzeExpense`, `textract:AnalyzeDocument`, S3 ARNs used by fallbacks. |

#### Architecture diagram — `cross_region_textract`

```mermaid
flowchart LR
  subgraph User["Actors"]
    U[Uploader / upstream system]
  end

  U -->|"PUT object"| SB[(S3 bucket)]
  SB -->|"s3:ObjectCreated"| L[Lambda invoice processor]

  subgraph LambdaRegion["Lambda region e.g. eu-north-1"]
    L --> DDB[(DynamoDB invoices)]
    L --> S3W[(S3 extracted .txt optional)]
    L --> BR[Bedrock Runtime invoke]
  end

  subgraph TextractRegion["TEXTRACT_REGION e.g. eu-central-1"]
    TX[(Amazon Textract AnalyzeExpense)]
  end

  subgraph BedrockRegion["BEDROCK_REGION"]
    BK[(Bedrock foundation model)]
  end

  L -->|"analyze_expense S3Object"| TX
  BR --> BK
```

---

### B. `Trigger_OCR_Function_FM_NoSQL/` — serverless “OCR” pipeline (Textract + FM + NoSQL)

**Purpose:** Same **business outcome** as above: invoices in S3 → structured data → Bedrock commentary → DynamoDB → optional text file in S3. README explicitly labels Textract step as **OCR**. Here, `textract = boto3.client('textract', region_name=os.environ['AWS_REGION'])`, so **Textract is pinned to the Lambda’s region**—no explicit `TEXTRACT_REGION` split in this variant.

**Practical implication:** Prefer this layout when Textract **and** Bedrock **and** bucket are intentionally **co-located** in one region; use `cross_region_textract/` when Bedrock quota or availability forces a **different region** than Textract.

**Files:**

| File | Role |
|------|------|
| `Trigger_OCR_Function_FM_NoSQL/lambda_function.py` | Textract AnalyzeExpense pipeline, Bedrock, DynamoDB, multi-strategy S3 save. |
| `Trigger_OCR_Function_FM_NoSQL/README.md` | End-to-end flow, `TEXTRACT_OUTPUT_BUCKET`, IAM-style notes. |
| `Trigger_OCR_Function_FM_NoSQL/ReadersAreTheLeaders.rtf` | Ancillary notes (bucket naming). |

**Root reference:** `README.md` (repo root) indexes this folder as *Serverless OCR pipeline: S3 → Lambda → Textract → DynamoDB*.

#### Architecture diagram — `Trigger_OCR_Function_FM_NoSQL`

```mermaid
flowchart TB
  subgraph SingleRegion["Typical: one AWS region"]
    S3I[(S3 upload bucket)]
    Lam[Lambda trigger]
    TX[(Textract AnalyzeExpense)]
    FM[(Bedrock)]
    DDB[(DynamoDB invoices)]
    S3O[(S3 output .txt optional)]
  end

  S3I -->|event| Lam
  Lam -->|read document from S3| TX
  Lam -->|structured + lines| FM
  Lam --> DDB
  Lam --> S3O
```

---

### C. `Textract_Algorythm/` — procedural notes only

**Purpose:** A **short runbook**, not runnable code: create Lambda, wire **S3 event notification**, add a **Lambda layer** from `textract-trp-layer.zip` (likely TRP / helper libraries for Textract parsing), set **Python 3.11**, upload `lambda_function.zip`, increase **timeout** (~1 minute), test by uploading under `UploadOnS3EventTrigger`.

**File:**

| File | Role |
|------|------|
| `Textract_Algorythm/ReadersAreTheLeaders` | Step list for manual AWS console / deploy steps. |

#### Architecture diagram — intended shape (from notes)

```mermaid
flowchart LR
  U[User upload] --> S3[(S3 prefix e.g. UploadOnS3EventTrigger/)]
  S3 -->|notify| L[Lambda]
  L --> Layer[Lambda layer textract-trp-layer.zip]
  Layer -.-> L
  L --> TX[(Amazon Textract)]
```

---

## 2. Document-type summary (Textract only)

| Source | Textract API | Output | Primary code |
|--------|----------------|--------|----------------|
| PDF / PNG / JPG / TIFF invoices | **`AnalyzeExpense`** | Structured fields, line text, optional Bedrock summary, DynamoDB row, `.txt` in S3 | `cross_region_textract/lambda_function.py`, `Trigger_OCR_Function_FM_NoSQL/lambda_function.py` |
| Manual Textract + layer setup | (runbook) | N/A — no code in repo | `Textract_Algorythm/ReadersAreTheLeaders` |

**Speech-to-text** (Amazon Transcribe) is documented separately: [transcribe.md](./transcribe.md).

---

## 3. Lambda variants — comparison (analysis-only)

This section is **analysis-only**. It does **not** change application code unless you explicitly ask for a refactor later.

The practical suggestion is: treat one implementation as the **canonical invoice-processing Lambda**, and treat the other as a **regional deployment variant** (or keep both, but document the deltas clearly). A quick diff between the two reveals that they are ~the same pipeline with a few important operational differences.

### 3.1 What’s common between both Textract Lambdas

Applies to:
- `cross_region_textract/lambda_function.py`
- `Trigger_OCR_Function_FM_NoSQL/lambda_function.py`

Common behavior:
- **Trigger**: both expect an S3 `ObjectCreated` event and pull `bucket`/`key` from `event['Records'][0]`.
- **Loop prevention**: both skip keys under `processed-text/` so writing extracted text doesn’t re-trigger the same Lambda.
- **Input support**: both validate extensions (`.pdf`, `.png`, `.jpg`, `.jpeg`, `.tiff`, `.tif`) and then call **Textract `analyze_expense`** using `Document: { S3Object: { Bucket, Name } }`.
- **Parsing**: both parse **invoice summary fields** (due date, receipt date, invoice id/number, total), build **line items** (ITEM + PRICE), and extract all LINE blocks as the “raw text lines” list.
- **Enrichment**: both run `enhance_with_bedrock(lines)` behind a `try/except` and write the result into `data['llm_analysis']` (falling back to an “Analysis unavailable …” string on error).
- **Persistence**: both write the structured record into **DynamoDB** table `invoices`.
- **Text artifact**: both attempt to save extracted text back to S3 using **multiple fallback strategies** (starting with `TEXTRACT_OUTPUT_BUCKET` when present).
- **Bedrock protection**: both include a `RateLimiter` (requests-per-minute) and `invoke_model_with_retry` (exponential backoff + jitter; special-case “tokens per day” style exhaustion).

### 3.2 The key differences (what matters operationally)

#### A) Region strategy (single-region vs explicit cross-region)

- `Trigger_OCR_Function_FM_NoSQL/lambda_function.py`
  - Reads `region = os.environ['AWS_REGION']`
  - Textract client: `boto3.client('textract', region_name=region)`
  - S3 client: `boto3.client('s3')` (implicit region)
  - DynamoDB: `boto3.resource('dynamodb')` (implicit region)
  - Bedrock runtime: `boto3.client('bedrock-runtime')` (implicit region)
  - Net effect: **everything follows the Lambda’s runtime region** (unless IAM / SDK default config overrides).

- `cross_region_textract/lambda_function.py`
  - Uses three explicit regions:
    - `lambda_region = os.environ.get('AWS_REGION', 'eu-central-1')` for **S3 + DynamoDB**
    - `textract_region = os.environ.get('TEXTRACT_REGION', 'eu-central-1')` for **Textract**
    - `bedrock_region = os.environ.get('BEDROCK_REGION', 'eu-north-1')` for **Bedrock runtime**
  - Net effect: **Textract and Bedrock can be split across regions** intentionally.

Why this matters:
- It’s useful when **Textract `AnalyzeExpense` availability** or **Bedrock quotas/model access** differ by region, or when you want to keep DynamoDB/S3 local to the Lambda region for latency/cost.

#### B) Bedrock model ID string drift

- `cross_region_textract/lambda_function.py`: `model_id = 'amazon.nova-micro-v1:0'`
- `Trigger_OCR_Function_FM_NoSQL/lambda_function.py`: `model_id = 'us.amazon.nova-micro-v1:0'`

Why this matters:
- Those are **not the same identifier**, which can change behavior/availability across regions/accounts. If you ever “standardize,” picking **one** model id scheme (and optionally making it an env var like `BEDROCK_MODEL_ID`) reduces surprises.

#### C) Explicit bucket notification / IaC vs assumed wiring

- `Transcribe/transcribe-two-trigger-stack.yaml` shows **merged** S3 notification updates via a custom resource — see [cloudformation.md](./cloudformation.md) and [transcribe.md](./transcribe.md).
- Textract folders ship **Lambda code + shell/README**; you still configure **S3 → Lambda** triggers and IAM yourself (`cross_region_textract/deploy.sh`, READMEs).
