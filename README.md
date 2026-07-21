# 🤖 GenAI — Generative AI & AWS Learning Projects

A curated collection of hands-on projects, notebooks, and scripts covering Generative AI, LLM fine-tuning, RAG pipelines, big data processing, and cloud storage engineering on AWS.

**Service-centric docs (architecture + pointers):** see [`docs/README.md`](docs/README.md).

---

## 📁 Repository Structure

```
GenAI/
├── BedrockConcepts/                  # Amazon Bedrock fundamentals & LLM inference
├── EMR/                              # Big Data processing with Amazon EMR
├── FineTune&DeployApplication/       # LLM fine-tuning & deployment on SageMaker
├── FineTune&DeployApplication-2/     # Variant fine-tuning project (alternate config)
├── FineTuning_&_Evaluating_LLMs/     # Step-by-step LLM fine-tuning + evaluation workflow
├── RAG_KB_TestQuery_Evaluate_GuardRail/ # Full RAG pipeline with Knowledge Bases & Guardrails
├── RawDataToVisualization/           # EC2-based data pipeline: raw data → visualization server
├── Secured_Scalable_Storage/         # S3 security, lifecycle, replication & backup patterns
├── docs/                             # AWS service–centric documentation (start at docs/README.md)
├── Trigger_OCR_Function_FM_NoSQL/    # Serverless OCR pipeline: S3 → Lambda → Textract → DynamoDB
├── prac_script/                      # Hadoop cluster setup & registration scripts
├── BareMetal_FM_Model_Install.rtf    # Guide: installing foundation models on bare-metal servers
└── hadoop_multi_install_seperate_JT_cloudage_1_.txt  # Hadoop multi-node install reference
```

---

## 🗂️ Project Descriptions

### 1. `BedrockConcepts/`
**Topic:** Amazon Bedrock fundamentals and LLM inference frameworks

An introductory module covering core Amazon Bedrock concepts. Includes a comparison of popular LLM inference frameworks and tooling to convert raw datasets into JSONL format for model training.

| File / Folder | Description |
|---|---|
| `Amazon Bedrock Concepts.pdf` | Reference PDF covering Bedrock service architecture, model access, and key API concepts |
| `llm_inference_frameworks_comparison.html` | Interactive HTML report comparing LLM inference frameworks (vLLM, TGI, Triton, etc.) |
| `convert_to_jsonl_with_pandas/` | Python scripts + Jupyter notebook to convert CSV datasets into JSONL format for fine-tuning |

---

### 2. `EMR/`
**Topic:** Big Data processing with Amazon EMR (Hive, PySpark, Serverless)

A multi-module project covering different ways to run distributed data jobs on AWS EMR — from Hive SQL queries to PySpark pipelines and EMR Serverless.

| Sub-folder / File | Description |
|---|---|
| `EMR_HIVE/` | Hive query scripts and Python log generator for raw application log data; includes `Hive.q`, `application_raw_data_logs.py`, and `Argument.rtf` (setup notes) |
| `EMR_KMS_ETL/` | PySpark ETL job with KMS encryption; processes `sales.csv` and `tripdata.csv` into Parquet format queryable via Athena |
| `EMR_PySpark_wordcount/` | Classic word-count PySpark job using `EnglishQuran.txt` as source data |
| `FireInTheScript/` | Shell scripts (`emr.sh`, `vpc_Uae.sh`) to spin up EMR clusters inside a custom UAE-region VPC |
| `Serverless/` | EMR Serverless job setup — trust policies, IAM access policies, and a Spark script for sentiment analysis on product reviews (`dataset_en_dev.json`) |
| `ngrams_analysis.hql` | Standalone Hive query for N-gram text analysis |

---

### 3. `FineTune&DeployApplication/`
**Topic:** End-to-end LLM fine-tuning and SageMaker endpoint deployment

A complete, documented guide for fine-tuning the **Dolly-3B** model using **LoRA (Low-Rank Adaptation)** on Amazon SageMaker, then deploying to a live inference endpoint.

| File / Folder | Description |
|---|---|
| `README.md` | Full project guide with 3-step quickstart, cost estimates, and troubleshooting |
| `Jupiter_notebook.ipynb` | Fine-tuning notebook trained on **SageMaker FAQs** (181 samples) |
| `Jupiterlab-notebook.ipynb` | Fine-tuning notebook trained on **Amazon Bedrock FAQs** (81 samples) |
| `AWS_SETUP_GUIDE.md` | Step-by-step AWS IAM, quota, and SageMaker Studio setup (10–15 min) |
| `FINE_TUNING_DEPLOYMENT_GUIDE.md` | Comprehensive guide covering LoRA config, training loop, and endpoint deployment |
| `QUICK_START.md` | 5-minute quick-start reference |
| `SETUP_QUICK_REFERENCE.md` | One-page cheat sheet for AWS setup |
| `sagemaker-session-policy.json` | IAM policy for remote IDE access to SageMaker |
| `requirements.txt` | Python dependencies |
| `data/` | Training CSVs: `amazon_sagemaker_faqs.csv` and `amazon_bedrock_faqs.csv` |
| `utils/` | `helpers.py` (prompt templates, data collator) and `deployment_model.py` (inference handler) |
| `Readers_Are_The_Leaders.pdf` | Supplementary reading / motivation document |
| `LambdaFunctions_API_GW/` | Lambda + API Gateway integration for model endpoint invocation |
| `website_artifacts/` | Frontend artifacts for interacting with the deployed model |

> **Key Concepts:** LoRA reduces trainable parameters by ~10,000×. Training cost < $0.50 on `ml.g4dn.xlarge`.

---

### 4. `FineTune&DeployApplication-2/`
**Topic:** Alternate fine-tuning project iteration

A parallel variant of the fine-tuning project — uses the same Jupyter notebooks and data structure but without the extended documentation suite. Useful for experimenting with different configurations.

| File / Folder | Description |
|---|---|
| `Jupiter_notebook.ipynb` | Fine-tuning notebook (SageMaker FAQs) |
| `Jupiterlab-notebook.ipynb` | Fine-tuning notebook (Bedrock FAQs) |
| `data/` | Training CSV data |
| `utils/` | Helper scripts and deployment model handler |
| `Readers_Are_The_Leaders.pdf` | Supplementary reading |
| `LambdaFunctions_API_GW/` | Lambda + API Gateway integration |
| `website_artifacts/` | Frontend artifacts |

---

### 5. `FineTuning_&_Evaluating_LLMs/`
**Topic:** Structured 4-notebook curriculum for fine-tuning and evaluating LLMs

A sequentially ordered project designed as a learning curriculum covering installation, fine-tuning, RAG integration, and rigorous model evaluation.

| File | Description |
|---|---|
| `1_install_packages.ipynb` | Environment setup — installs all required packages and dependencies |
| `2_Fine-Tuning.ipynb` | LLM fine-tuning walkthrough using PEFT/LoRA techniques |
| `3_RAG.ipynb` | Retrieval-Augmented Generation (RAG) implementation and integration |
| `4_Evaluate_Models.ipynb` | Model evaluation using benchmark datasets and metrics |
| `READ_ME_FIRST.pdf` | **Start here** — project overview, prerequisites, and learning objectives |
| `crows-pairs_sample.jsonl` | Sample bias evaluation dataset (CrowS-Pairs benchmark) |
| `crows_pairs_anonymized.csv` | Full CrowS-Pairs dataset for bias/fairness evaluation |
| `model_evaluation_report.pdf` | Generated evaluation report with model performance metrics |
| `sagemaker-faqs.pdf` | SageMaker FAQ reference used as training/RAG data source |
| `start_jupyter.sh` | Shell script to launch the Jupyter environment |

> **Recommended order:** Read `READ_ME_FIRST.pdf` → Run notebooks 1 → 2 → 3 → 4 sequentially.

---

### 6. `RAG_KB_TestQuery_Evaluate_GuardRail/`
**Topic:** Full RAG pipeline with AWS Knowledge Bases, evaluation, and Guardrails

An end-to-end RAG system built on Amazon Bedrock Knowledge Bases, including query testing, automated evaluation, and content safety via Guardrails.

| File | Description |
|---|---|
| `1_RAG.ipynb` | Core RAG implementation — document ingestion, chunking, and retrieval |
| `2_AWS_KB.ipynb` | Amazon Bedrock Knowledge Base setup — S3 data source, embeddings, and sync |
| `3_TestQuery.ipynb` | Query testing notebook — run test questions against the Knowledge Base |
| `4_Evalute.ipynb` | RAG evaluation — relevance, faithfulness, and answer quality metrics |
| `5_Guardrail.ipynb` | Amazon Bedrock Guardrails — content filtering, PII protection, and topic denial |
| `cloudage_financial_10K.pdf` | **Source document** — Cloudage Financial 10-K annual report used as the RAG corpus |
| `images/` | Architecture diagrams and screenshots |

> The `cloudage_financial_10K.pdf` is the primary knowledge source ingested into the Bedrock Knowledge Base. All queries and evaluations are grounded on this document.

---

### 7. `RawDataToVisualization/`
**Topic:** EC2-hosted data visualization server

A lightweight server setup to transform raw data into visual outputs, deployed on an EC2 instance.

| File | Description |
|---|---|
| `server.py` | Python web server that serves data visualizations |
| `run_on_ec2` | Shell commands / instructions for deploying and running the server on EC2 |
| `HowTo__ReadMeFirst.txt.rtf` | Setup guide — read this before deploying |

---

### 8. `Secured_Scalable_Storage/`
**Topic:** S3 security, governance, lifecycle management, and backup patterns

A comprehensive set of IAM policies, lifecycle rules, replication configurations, and backup scripts for building production-grade S3 storage on AWS.

| Sub-folder / File | Description |
|---|---|
| `Permissions/` | S3 bucket policies: `CORS_policy.json` (cross-origin config) and `public_readonly_files.json` (read-only public access policy) |
| `Replication_Policies_S3/` | Cross-region replication (CRR) setup: `replication_policy.json`, `trust_policy.json`, `permissions-policy.json`, `rep_plcy_fine_tune.json`, step-by-step `ReplicationSteps.txt`, `Steps_Replication.rtf`, and `replication-instructions.pdf` |
| `S3_BackUp/` | S3 backup scripts (`backup.sh`, `s3_backup.sh`), CRR test files (`crr.txt`, `crr-test.txt`), and `BackupNotes.txt` |
| `TO_DO_List/` | Reference library: `README.pdf` (project overview), `aws-cli.pdf` (AWS CLI full guide), `s3-userguide.pdf` (S3 User Guide), `PracticeFiles.rtf` (practice notes) |
| `s3_lifecycle_policies/` | JSON lifecycle policies: `standard_transition_policy.json`, `glacier_transition_policy.json`, `intelligent_tiering_policy.json`, `multiple_transitions_policy.json`, `tag_based_policy.json`, `abort_multipart_uploads_policy.json`, `hipaa_compliant_policy.json`, `implementation_instructions.md` |

---

### 9. `Trigger_OCR_Function_FM_NoSQL/`
**Topic:** Serverless invoice processing pipeline with OCR, AI analysis, and NoSQL storage

An event-driven, fully serverless architecture that automatically processes uploaded invoice images/PDFs using AWS Textract (OCR), Amazon Bedrock (AI analysis), and DynamoDB (storage).

```
S3 Upload → Lambda Trigger → Textract (OCR) → Bedrock AI (Nova Lite) → DynamoDB
                                    ↓
                            S3 (Processed Text Backup)
```

| File | Description |
|---|---|
| `lambda_function.py` | Core Lambda handler with 4-strategy fallback for S3 output, Textract expense analysis, Bedrock AI enrichment, and DynamoDB persistence |
| `README.md` | Full setup guide — IAM permissions, environment variables, DynamoDB schema, and troubleshooting |
| `invoices/` | Sample invoice files for testing the pipeline |
| `ReadersAreTheLeaders.rtf` | Supplementary motivational/reading notes |

> **DynamoDB Schema:** Stores `invoice_id`, `invoice_number`, `due_date`, `total`, `line_items[]`, and `llm_analysis` per document.

---

### 10. `prac_script/`
**Topic:** Hadoop cluster setup automation

Shell scripts for installing and registering a multi-node Hadoop cluster with a separate Job Tracker, following a cloud-adjacent architecture.

| File | Description |
|---|---|
| `install.sh` | Automated Hadoop installation script for multi-node setup |
| `register.sh` | Node registration script to connect worker nodes to the cluster |
| `hadoop_3_Pipiline.rtf` | Notes and pipeline description for the Hadoop 3.x setup |

---

## 📄 Root-Level Files

| File | Description |
|---|---|
| `BareMetal_FM_Model_Install.rtf` | Step-by-step guide for installing foundation models (e.g., Llama, Mistral) on bare-metal GPU servers without managed cloud services |
| `hadoop_multi_install_seperate_JT_cloudage_1_.txt` | Reference text file for multi-node Hadoop installation with a dedicated, separately hosted Job Tracker node — used for the Cloudage infrastructure setup |

---

## 🧭 Learning Path

If you're new to this repository, here's a suggested progression:

```
Beginner
  └─ 1. BedrockConcepts/              → Understand Amazon Bedrock & LLM inference
  └─ 2. FineTuning_&_Evaluating_LLMs/ → Learn fine-tuning basics (run notebooks 1→4)

Intermediate
  └─ 3. FineTune&DeployApplication/   → Fine-tune Dolly-3B and deploy to SageMaker endpoint
  └─ 4. RAG_KB_TestQuery_Evaluate_GuardRail/ → Build production RAG with evaluation & safety

Advanced
  └─ 5. Trigger_OCR_Function_FM_NoSQL/ → Build serverless AI pipelines
  └─ 6. EMR/                           → Run distributed big data jobs (Hive, PySpark)
  └─ 7. Secured_Scalable_Storage/      → Harden S3 for production workloads
  └─ 8. RawDataToVisualization/        → Deploy EC2 data visualization service
```

---

## 🛠️ Common Prerequisites

- **AWS Account** with appropriate IAM permissions
- **AWS CLI** configured (`aws configure`)
- **Python 3.8+** and `pip`
- **Jupyter Lab / Notebook** for `.ipynb` files
- **Amazon SageMaker** access (for fine-tuning projects)
- **Amazon Bedrock** model access enabled (Nova Lite, Titan Embeddings)

---

## 📌 Notes

- Most projects target the **`us-east-1`** AWS region unless otherwise specified.
- `.rtf` files are rich-text notes — open with TextEdit (macOS), WordPad (Windows), or any RTF-compatible reader.
- PDF files in each project serve as **reference documentation** or **training data** for RAG systems.
- Always **delete SageMaker endpoints** after use to avoid ongoing charges.

---

*Last updated: April 2026*
