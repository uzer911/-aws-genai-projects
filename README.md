# AWS Generative AI Projects

![Project Status](https://img.shields.io/badge/Status-Active-green)

## Table of Contents

- [Overview](#overview)
- [Projects Included](#projects-included)
- [Getting Started](#getting-started)
  - [Prerequisites](#prerequisites)
  - [Setup](#setup)
- [Contributing](#contributing)
- [License](#license)

## Overview

This repository contains a collection of hands-on projects demonstrating various aspects of AWS Generative AI. It covers key areas such as Large Language Model (LLM) fine-tuning, Retrieval Augmented Generation (RAG) with Bedrock, serverless OCR, big data processing with EMR, and robust S3 storage patterns. Each project is designed to provide practical experience with AWS services for building and deploying GenAI solutions.

## Projects Included

This repository encompasses several distinct projects and modules:

| Project/Module Name               | Description                                                                                                                               |
| :-------------------------------- | :---------------------------------------------------------------------------------------------------------------------------------------- |
| `FineTune&DeployApplication`      | LLM fine-tuning with LoRA on SageMaker and deployment strategies.                                                                         |
| `RAG_KB_TestQuery_Evaluate_GuardRail` | Implementing Retrieval Augmented Generation (RAG) using AWS Bedrock, including knowledge base integration, testing, evaluation, and guardrails. |
| `Textract_Algorythm`              | Serverless Optical Character Recognition (OCR) solutions leveraging AWS Textract and Lambda.                                              |
| `EMR`                             | Big data processing and analytics using Amazon EMR.                                                                                       |
| `Secured_Scalable_Storage`        | Best practices and patterns for production-grade S3 storage, focusing on security and scalability.                                        |
| `Transcribe`                      | Audio transcription services using AWS Transcribe.                                                                                        |
| `cross_region_textract`           | Demonstrates cross-region data processing with Textract.                                                                                  |
| `BedrockConcepts`                 | Foundational concepts and examples for working with AWS Bedrock.                                                                          |
| `RawDataToVisualization`          | End-to-end pipeline from raw data ingestion to visualization.                                                                             |
| `Trigger_OCR_Function_FM_NoSQL`   | Event-driven OCR function triggered by NoSQL database events.                                                                             |

## Getting Started

To get started with these projects, follow the general setup instructions below. Specific project directories may contain additional `README.md` files with more detailed instructions.

### Prerequisites

-   An AWS Account with appropriate permissions.
-   AWS CLI configured.
-   Python 3.8+ and `pip`.
-   Jupyter Notebook or JupyterLab for running `.ipynb` files.

### Setup

1.  **Clone the repository**:
    ```bash
    git clone https://github.com/uzer911/-aws-genai-projects.git
    cd -aws-genai-projects
    ```

2.  **Install Python dependencies** (if a `requirements.txt` is present in a specific project directory):
    ```bash
    pip install -r requirements.txt
    ```

3.  **Navigate to the desired project directory** and follow its specific instructions.

## Contributing

Contributions are welcome! If you have improvements or new projects to add, please fork the repository and submit a pull request.

## License

This project is licensed under the MIT License. See the `LICENSE` file for details. (Placeholder - assuming MIT, will verify or adjust if a LICENSE file exists.)
