UV ?= uv
SAM ?= sam
UV_CACHE_DIR ?= .uv-cache

export UV_CACHE_DIR

.PHONY: install lock export-requirements lint test run-api invoke-health sam-validate sam-build sam-local-api sam-invoke-health ingest-sample run-eval sync-kb seed-golden clean

install:
	$(UV) sync --dev

lock:
	$(UV) lock

export-requirements:
	$(UV) export --quiet --format requirements.txt --no-dev --no-hashes --no-emit-project --output-file src/requirements.txt

lint:
	$(UV) run ruff check .

test:
	PYTHONPATH=src $(UV) run pytest

run-api:
	PYTHONPATH=src $(UV) run python -m lambdas.api.app

invoke-health:
	PYTHONPATH=src $(UV) run python -m lambdas.api.app

sam-validate:
	$(UV) run $(SAM) validate

sam-build: export-requirements
	$(UV) run python -m ensurepip --upgrade
	$(UV) run $(SAM) build

sam-local-api: sam-build
	$(UV) run $(SAM) local start-api

sam-invoke-health: sam-build
	$(UV) run $(SAM) local invoke ApiFunction --event events/health.json

ingest-sample:
	$(UV) run python scripts/ingest_sample_docs.py

run-eval:
	$(UV) run python scripts/run_eval.py

sync-kb:
	$(UV) run python scripts/sync_kb.py

seed-golden:
	$(UV) run python scripts/seed_golden_dataset.py

clean:
	rm -rf .aws-sam .pytest_cache .ruff_cache .mypy_cache .uv-cache .venv .coverage
