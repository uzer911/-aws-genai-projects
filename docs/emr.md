# Amazon EMR & EMR Serverless (GenAI repo)

_Distributed data processing — Hive, PySpark, cluster bootstrap scripts._  
_See also: [documentation hub](./README.md) · [s3](./s3.md) (inputs/outputs)_

The **`EMR/`** folder collects multiple styles of big-data workloads: classic EMR with Hive/PySpark, VPC bootstrap scripts, and **EMR Serverless** job artifacts.

---

## Module map

| Subfolder / file | Role |
|------------------|------|
| `EMR_HIVE/` | `Hive.q`, `application_raw_data_logs.py` (log-style data generator), `Argument.rtf` |
| `EMR_KMS_ETL/` | PySpark ETL `spark-etl.py` — KMS angle; sample CSV inputs referenced in root README (`sales.csv`, `tripdata.csv`) |
| `EMR_PySpark_wordcount/` | `word_count.py` over `EnglishQuran.txt` |
| `FireInTheScript/` | `emr.sh`, `vpc_Uae.sh` — cluster / VPC bootstrap automation |
| `Serverless/` | Trust + access policy text files, `reviews.py`, `dataset_en_dev.json` — sentiment-style Spark job inputs |
| `ngrams_analysis.hql` | Standalone Hive N-gram analysis |

---

## Logical architecture

```mermaid
flowchart TB
  subgraph Data["Data lake"]
    RAW[(S3 / raw files)]
    CUR[(S3 / curated Parquet etc.)]
  end

  subgraph EMR["Amazon EMR"]
    H[Hive queries]
    P[PySpark jobs]
    RAW --> H --> CUR
    RAW --> P --> CUR
  end

  subgraph EMRSrv["EMR Serverless"]
    J[Spark job definition]
    RAW --> J --> CUR
  end
```

---

## Related storage docs

ETL samples assume secure object storage patterns — align bucket policies and KMS usage with [s3.md](./s3.md) and org standards.

---

## Non-AWS note

`prac_script/` (repo root) covers **self-managed Hadoop** installs — out of EMR scope but related learning path in root README.
