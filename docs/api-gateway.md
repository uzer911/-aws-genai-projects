# Amazon API Gateway (GenAI repo)

_REST facade for SageMaker-backed inference._  
_See also: [documentation hub](./README.md) · [sagemaker](./sagemaker.md) · [lambda](./lambda.md)_

---

## Where it lives

| Path | Role |
|------|------|
| `FineTune&DeployApplication/LambdaFunctions_API_GW/generative-ai-Rest-api-prod-swagger-apigateway.json` | Exported Swagger / OpenAPI for REST API integration |
| `FineTune&DeployApplication/LambdaFunctions_API_GW/lambda_function.py` | Lambda proxy: parses HTTP body, calls **`sagemaker-runtime`** **`invoke_endpoint`** |
| `FineTune&DeployApplication-2/LambdaFunctions_API_GW/` | Parallel copy for alternate project iteration |
| `FineTune&DeployApplication/website_artifacts/` | Static frontend assets consuming the API |

Duplicate **`FineTune&DeployApplication-2`** tree mirrors the same integration pattern.

---

## Request flow

```mermaid
sequenceDiagram
  participant Browser as Client
  participant APIGW as API Gateway
  participant Lambda
  participant SM as SageMaker endpoint

  Browser->>APIGW: POST JSON body (prompt / inputs)
  APIGW->>Lambda: Proxy integration
  Lambda->>SM: invoke_endpoint
  SM-->>Lambda: inference JSON
  Lambda-->>Browser: HTTP response + CORS headers
```

---

## Configuration notes

- Lambda expects **`ENDPOINT_NAME`** environment variable (see comments at top of `lambda_function.py`).
- Handler comments specify **Python 3.11** / **x86_64** as used in the original exercise.

---

## Security reminders

CORS in sample Lambda uses permissive **`Access-Control-Allow-Origin: *`** — acceptable for demos; lock down for production (specific origins, auth, usage plans / API keys).
