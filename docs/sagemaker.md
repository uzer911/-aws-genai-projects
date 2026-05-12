# Amazon SageMaker (GenAI repo)

_Service-centric doc — fine-tuning LoRA on SageMaker and serving inference endpoints._  
_See also: [documentation hub](./README.md) · [lambda](./lambda.md) · [api-gateway](./api-gateway.md) · [iam](./iam.md)_

This repo uses SageMaker primarily for **LLM fine-tuning** (e.g. **Dolly-3B** with **LoRA**) and **real-time inference endpoints**. REST exposure is implemented via **API Gateway + Lambda** that invokes **`sagemaker-runtime`**.

---

## Where it lives

| Location | Contents |
|----------|-----------|
| `FineTune&DeployApplication/` | Primary documented track: guides (`README.md`, `AWS_SETUP_GUIDE.md`, `FINE_TUNING_DEPLOYMENT_GUIDE.md`, quick refs), notebooks (`Jupiter_notebook.ipynb`, `Jupiterlab-notebook.ipynb`), `data/` CSVs, `utils/helpers.py`, `utils/deployment_model.py`, `sagemaker-session-policy.json`, `LambdaFunctions_API_GW/`, `website_artifacts/` |
| `FineTune&DeployApplication-2/` | Alternate iteration — same structural pieces with lighter markdown footprint |
| `FineTuning_&_Evaluating_LLMs/` | Curriculum notebooks (`1_install_packages` → `4_Evaluate_Models`), CrowS-Pairs sample data, `start_jupyter.sh` |

---

## Architecture — train → endpoint → client

```mermaid
flowchart LR
  subgraph SM["SageMaker"]
    NB[Jupyter / Studio notebooks]
    TR[Training job LoRA]
    EP[Realtime endpoint]
    NB --> TR --> EP
  end

  subgraph API["Public-ish API"]
    APIGW[API Gateway]
    LM[Lambda]
    APIGW --> LM --> EP
  end

  U[Client / website] --> APIGW
```

---

## Lambda ↔ endpoint contract

`FineTune&DeployApplication/LambdaFunctions_API_GW/lambda_function.py` (mirrored in `-2/`):

- **`boto3.client("sagemaker-runtime")`**
- **`invoke_endpoint`** with `EndpointName=os.environ["ENDPOINT_NAME"]`
- Request body supports **`inputs`** or **`prompt`**; forwards **`parameters`** (`max_new_tokens`, `temperature`, `top_p`, `do_sample`)

---

## IAM

Example session policy for Studio / remote IDE: `FineTune&DeployApplication/sagemaker-session-policy.json`. Full matrix: [iam.md](./iam.md).

---

## Cost / hygiene

Root **README** reminds you to **delete endpoints** after experiments to avoid ongoing charges. Apply lifecycle discipline for notebook instances and endpoints alike.
