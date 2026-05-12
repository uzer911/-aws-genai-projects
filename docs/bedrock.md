# Amazon Bedrock (GenAI repo)

_All Bedrock-related learning and integration paths in one place._  
_See also: [documentation hub](./README.md) · [textract](./textract.md) (Bedrock enriches invoice text) · [sagemaker](./sagemaker.md) (separate managed training/deploy path)_

Bedrock is used in three ways across this repository:

1. **Concepts & data prep** — PDF/HTML references and CSV → JSONL tooling for fine-tuning-style datasets.
2. **Runtime invocation from Lambda** — `bedrock-runtime` `invoke_model` after Textract extracts invoice lines (Nova Micro model ids vary by variant — see [textract.md](./textract.md) §3).
3. **Knowledge Bases, retrieval, evaluation, Guardrails** — Jupyter notebooks building RAG on a PDF corpus.

Utility script at repo root: **`check_bedrock_access.py`** — smoke-tests **`amazon.nova-micro-v1:0`** via **`bedrock-runtime`** **`converse`** in **`us-east-1`** (adjust profile/region/model as needed for your account).

---

## Project map

| Area | Path | Focus |
|------|------|--------|
| Concepts | `BedrockConcepts/` | PDF concepts doc, `llm_inference_frameworks_comparison.html`, `convert_to_jsonl_with_pandas/` (notebook + CSV sample) |
| Invoice enrichment | `cross_region_textract/lambda_function.py`, `Trigger_OCR_Function_FM_NoSQL/lambda_function.py` | `invoke_model`, rate limit + retries |
| RAG / KB / safety | `RAG_KB_TestQuery_Evaluate_GuardRail/` | Notebooks `1_RAG` … `5_Guardrail`, source PDF `cloudage_financial_10K.pdf`, `images/` diagrams |
| Training-flavored FAQs | `FineTune&DeployApplication/` / `-2/` data | `amazon_bedrock_faqs.csv` used with SageMaker notebooks (Bedrock *topics*, not Bedrock API for training) |

---

## Architecture — Bedrock in the Textract pipelines

Textract supplies **text lines**; Bedrock returns **LLM analysis** stored on the invoice record.

```mermaid
flowchart LR
  TX[(Textract AnalyzeExpense)]
  L[Lambda]
  BR[bedrock-runtime invoke_model]
  FM[(Foundation model e.g. Nova Micro)]
  DDB[(DynamoDB)]

  TX --> L --> BR --> FM
  L --> DDB
```

---

## Architecture — RAG + Knowledge Base + Guardrails (notebooks)

Logical flow represented by notebook sequence:

```mermaid
flowchart TB
  CORP[Source PDF / corpus]
  NB1[1_RAG.ipynb]
  NB2[2_AWS_KB.ipynb]
  NB3[3_TestQuery.ipynb]
  NB4[4_Evalute.ipynb]
  NB5[5_Guardrail.ipynb]

  CORP --> NB1
  NB1 --> NB2 --> NB3 --> NB4 --> NB5
```

---

## Practices mirrored in code

- **Throttling:** Invoice Lambdas use a minute-bucket rate limiter + exponential backoff on **`ThrottlingException`**, with a fast-fail path when daily token quota messages appear.
- **Model identifiers:** Repo uses both regional inference-profile style ids (`us.amazon.nova-micro-v1:0`) and simpler ids (`amazon.nova-micro-v1:0`) depending on file — align per environment (see [textract.md](./textract.md) §3.2).
- **Access checks:** Run `check_bedrock_access.py` after enabling model access in the console.

---

## Related IAM

Bedrock **`bedrock:InvokeModel`** appears in `cross_region_textract/iam-policy.json` (example resources include foundation-model and inference-profile ARNs). Consolidated discussion: [iam.md](./iam.md).
