PYTHON ?= python

.PHONY: install lint test run-api invoke-health ingest-sample run-eval sync-kb seed-golden

install:
	$(PYTHON) -m pip install -e ".[dev]"

lint:
	$(PYTHON) -m ruff check .

test:
	$(PYTHON) -m pytest

run-api:
	$(PYTHON) -m app.handlers.api

invoke-health:
	$(PYTHON) -m app.handlers.api

ingest-sample:
	$(PYTHON) scripts/ingest_sample_docs.py

run-eval:
	$(PYTHON) scripts/run_eval.py

sync-kb:
	$(PYTHON) scripts/sync_kb.py

seed-golden:
	$(PYTHON) scripts/seed_golden_dataset.py
