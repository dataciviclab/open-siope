# CLI toolkit del Lab. La memoria DuckDB è controllata da safe_connect
# (lab-connectors) via env DUCKDB_MEMORY_LIMIT (default 2GB); nel CI
# (runner 2GB RAM) il pipeline imposta 1.5GB.
TOOLKIT = toolkit
PYTHON ?= python3

# Selezione anni: vuoto = tutti gli anni configurati;
# "latest" = ultimo anno configurato per ogni dataset; oppure lista
# esplicita comma-separated (es. 2026,2025).
# In CI arriva dal reusable (input `years` -> DCL_PIPELINE_YEARS).
YEARS ?= $(DCL_PIPELINE_YEARS)
STEP ?= all

# --- Support seeds (eseguire prima dei dataset principali) ---
SUPPORT := $(shell find support -name dataset.yml 2>/dev/null | sort)

# Ordine vincolato: bilancio dipende dai clean locali di entrate/uscite.
DATASETS := \
	datasets/siope-entrate/dataset.yml \
	datasets/siope-uscite/dataset.yml \
	datasets/siope-bilancio/dataset.yml

SUPPORT_BATCH := .tmp/support.txt
DATASET_BATCH := .tmp/datasets.txt
CHECK_BATCH := .tmp/check.txt
YEAR_FLAG = $(if $(strip $(YEARS)),--years "$(strip $(YEARS))",)

config_for = $(firstword $(wildcard datasets/$(1)/dataset.yml support/$(1)/dataset.yml))

.PHONY: seeds run run-all run-batch run-raw run-clean run-mart batch-all \
        run/% status/% check verify test clean clean-runs registry registry-write help FORCE

$(SUPPORT_BATCH): FORCE
	@mkdir -p .tmp
	@printf '%s\n' $(SUPPORT) > $@

$(DATASET_BATCH): FORCE
	@mkdir -p .tmp
	@printf '%s\n' $(DATASETS) > $@

$(CHECK_BATCH): FORCE
	@mkdir -p .tmp
	@printf '%s\n' $(SUPPORT) $(DATASETS) > $@

# --- Support seeds ----------------------------------------------------------

seeds: $(SUPPORT_BATCH)
	@if grep -q . $(SUPPORT_BATCH); then \
		$(TOOLKIT) run --batch $(SUPPORT_BATCH) --step all; \
	else \
		echo "Nessun support dataset"; \
	fi

# --- Dataset principali -----------------------------------------------------
# SIOPE = dataset collegati: bilancio dipende dai clean locali di
# entrate/uscite → l'ordine di run-all è vincolato (seeds → entrate → uscite → bilancio).

run: $(DATASET_BATCH)
	@$(TOOLKIT) run --batch $(DATASET_BATCH) --step all $(YEAR_FLAG)

run-all: seeds run

# Alias di compatibilita' per singolo dataset
run-entrate:
	@$(TOOLKIT) run --config datasets/siope-entrate/dataset.yml $(YEAR_FLAG)
run-uscite:
	@$(TOOLKIT) run --config datasets/siope-uscite/dataset.yml $(YEAR_FLAG)
run-bilancio:
	@$(TOOLKIT) run --config datasets/siope-bilancio/dataset.yml $(YEAR_FLAG)

run-batch:
	@if [ -s batch.txt ]; then \
		$(TOOLKIT) run --batch batch.txt --step $(STEP) $(YEAR_FLAG); \
	else \
		echo "Nessun dataset da processare"; \
	fi

batch-all:
	@printf '%s\n' $(SUPPORT) $(DATASETS) > batch.txt
	@echo "📦 $$(grep -c . batch.txt) dataset in batch.txt"

# Fasi del batch (ordine entrate → uscite → bilancio):
# richiedono gli input del layer in locale (raw per clean, clean per mart).
run-raw: $(DATASET_BATCH)
	@$(TOOLKIT) run --batch $(DATASET_BATCH) --step raw $(YEAR_FLAG)

run-clean: $(DATASET_BATCH)
	@$(TOOLKIT) run --batch $(DATASET_BATCH) --step clean $(YEAR_FLAG)

run-mart: $(DATASET_BATCH)
	@$(TOOLKIT) run --batch $(DATASET_BATCH) --step mart $(YEAR_FLAG)

run/% run-%:
	@cfg="$(call config_for,$*)"; \
	test -n "$$cfg" || { echo "❌ Dataset '$*' non trovato"; exit 1; }; \
	$(TOOLKIT) run --config "$$cfg" $(YEAR_FLAG)

status/% status-%:
	@cfg="$(call config_for,$*)"; \
	test -n "$$cfg" || { echo "❌ Dataset '$*' non trovato"; exit 1; }; \
	$(TOOLKIT) inspect runs --config "$$cfg"

# --- Validazione config -----------------------------------------------------

check: $(CHECK_BATCH)
	@$(TOOLKIT) run preflight --batch $(CHECK_BATCH)

# --- Verify output ----------------------------------------------------------

verify:
	$(PYTHON) scripts/verify_output.py --year all

test:
	$(PYTHON) -m pytest tests/ -q

# --- Pulizia -----------------------------------------------------------------

clean:
	rm -rf out/data/_runs out/data/probe out/data/raw out/data/clean out/data/mart out/data/cross .tmp/ batch.txt

clean-runs:
	rm -rf out/data/_runs/

# --- Registry (artifact catalogo — dry-run di default) -----------------------

registry:
	$(TOOLKIT) registry build --prefix siope

registry-write:
	$(TOOLKIT) registry build --prefix siope --write

FORCE:

help:
	@echo "open-siope — Makefile (toolkit)"
	@echo ""
	@echo "  make check                       preflight aggregato (support + dataset)"
	@echo "  make run-all                     seeds + batch dataset (entrate → uscite → bilancio)"
	@echo "  make run                         batch dataset (senza seeds)"
	@echo "  make run-raw|run-clean|run-mart  batch dataset su un solo layer"
	@echo "  make run/<slug>                  pipeline di un dataset (es. run/siope-entrate)"
	@echo "  make status/<slug>               ultimo run e stato di un dataset"
	@echo "  make batch-all + run-batch       esecuzione selettiva da batch.txt"
	@echo "  make verify                      verifica output (scripts/verify_output.py)"
	@echo "  make test                        pytest su tests/"
	@echo "  make registry | registry-write   catalogo artifact"
	@echo "  make clean | clean-runs          pulizia output / run record"
	@echo ""
	@echo "Variabili: YEARS=latest|2026,2025  STEP=all|raw|clean|mart (run-batch)"
