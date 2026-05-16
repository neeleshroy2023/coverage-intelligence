# Coverage Intelligence Generator

A no-agent generative AI system for turning insurance documents and support-ticket context into reliable, cited coverage intelligence.

This repository is organized around a production-minded workflow for insurance operations:

- ingest policy, quote, endorsement, and support documents
- extract structured fields and page-level evidence
- retrieve grounded source chunks with metadata filters
- generate cited summaries, comparisons, and ticket drafts
- validate outputs before anything reaches a human reviewer

The system is intentionally not agentic. The application code owns the workflow, retrieval, validation, and routing. The model only performs controlled language transformation inside a fixed schema.

## What This Project Covers

Primary use cases:

- coverage summary generation
- quote vs policy comparison
- endorsement impact analysis
- support ticket answer drafting
- coverage gap detection and review flagging

Supported document types in the MVP:

- policy documents
- quote documents
- endorsement documents
- support ticket email/body text

COI generation is explicitly deferred because it carries a higher compliance and E&O risk surface.

## Core Design Rules

- Code owns workflow.
- LLMs do not decide what to do next.
- Retrieval is filtered by account, policy, document type, and effective dates.
- Structured output is required for generation tasks.
- Every material coverage claim needs a source citation.
- Missing or unclear facts should be returned as `unknown` or `needs_review`, not guessed.
- Human review is required for risky broker-facing output.

## Architecture At A Glance

The implemented infrastructure is AWS SAM:

- API Gateway HTTP API plus Lambda for API delivery
- S3 for raw documents and generated artifacts
- Textract for OCR and layout-aware extraction
- DynamoDB or PostgreSQL for document metadata and request state
- Bedrock Knowledge Bases plus OpenSearch Serverless for retrieval
- Bedrock models for generation
- Bedrock Guardrails plus application-level validation for safety
- CloudWatch and tracing for observability

Main pipeline:

```text
Upload document
-> store raw file
-> extract text and tables
-> classify document type
-> extract structured fields
-> chunk with metadata
-> sync retrieval index
-> retrieve grounded evidence
-> generate cited output
-> validate output
-> store audit trail
```

## Repository Layout

Relevant top-level modules and files:

- `template.yaml` - AWS SAM infrastructure for Lambda, API Gateway, S3, DynamoDB, and IAM
- `samconfig.toml` - default SAM build/deploy/local settings
- `src/lambdas/api/` - Lambda HTTP API handler
- `src/requirements.txt` - SAM runtime requirements exported from `uv.lock`
- `events/` - local SAM invoke events
- `scripts/` - ingestion, KB sync, evaluation, and dataset seeding scripts
- `docs/` - architecture, prompts, data model, and evaluation notes
- `tests/` - unit and future integration/evaluation tests

The local entry point currently exposes a Lambda-style handler at `src/lambdas/api/app.py` with a `GET /health` route.

## Local Development

Python requirements are defined in `pyproject.toml` and locked with `uv.lock`:

- Python 3.12
- AWS SAM CLI
- `uv`
- `pydantic`
- `boto3`
- `aws-lambda-powertools`
- `pytest`, `ruff`, `mypy`, and `moto` for development

Common commands:

```text
make install
make lint
make test
make run-api
make invoke-health
make sam-validate
make sam-build
make sam-invoke-health
make sam-local-api
make ingest-sample
make sync-kb
make seed-golden
make run-eval
```

`make sam-build` exports `src/requirements.txt` from `uv.lock`, ensures the `uv` virtualenv has `pip` for SAM's Python builder, and runs `sam build` through `uv` so SAM sees the Python 3.12 runtime.

Current health check behavior:

- `GET /health` returns `{"status": "ok"}`
- unknown routes return `404`

## MVP Build Order

The build reference recommends this order:

1. project skeleton
2. document upload and metadata storage
3. Textract extraction
4. document classification
5. structured field extraction
6. metadata-rich chunking
7. Bedrock Knowledge Base setup
8. retrieval wrapper
9. coverage summary generation
10. schema and citation validation
11. quote vs policy diff
12. endorsement impact summary
13. ticket answer drafting
14. evaluation dataset and regression checks
15. guardrails and review console
16. CI/CD and production hardening

## Evaluation And Safety

The repository is designed to measure more than answer quality:

- retrieval hit rate
- citation accuracy
- field extraction accuracy
- JSON validity
- hallucination rate
- human acceptance rate
- latency and cost per request

Safety controls include:

- Bedrock Guardrails
- schema validation
- citation validation
- business-rule validation
- immutable audit logging
- human review gating for broker-facing output
