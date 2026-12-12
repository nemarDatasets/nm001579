# variables:
include code/config.env
VENV_DIR = venv
PYTHON = python3
PIP = $(VENV_DIR)/bin/pip
ACTIVATE = . $(VENV_DIR)/bin/activate
REQUIREMENTS = requirements.txt
HEUDICONV_VERSION = 1.3.0
SUBJECTS = $(shell seq -w 1 30)
USER_ID = $(shell id -u)
GROUP_ID = $(shell id -g)

.PHONY: all
all: install

# create virtual environment
.PHONY: venv
venv:
	$(PYTHON) -m venv $(VENV_DIR)

# install dependencies
.PHONY: install
install: venv $(REQUIREMENTS)
	$(PIP) install --upgrade pip
	$(PIP) install -r $(REQUIREMENTS)

# freeze current dependencies to requirements.txt
.PHONY: freeze
freeze: venv
	$(PIP) freeze > $(REQUIREMENTS)

.PHONY: anat
anat:
	@$(foreach sub,$(SUBJECTS), \
		docker run --rm -u $(USER_ID):$(GROUP_ID) -v $(RAW_DIR)/data-MRI/:/input:ro -v $(CURDIR):/output:rw -v $(CURDIR)/code:/code:ro \
		nipy/heudiconv:$(HEUDICONV_VERSION) -d /input/MFR{subject}/*IMA \
		-s $(sub) -o /output -f code/heudiconv_heuristic.py -c dcm2niix --bids --overwrite;)

.PHONY: defacing
defacing:
	sh code/defacing.sh $(CURDIR)

.PHONY: meg
meg:
	python code/convert_to_bids.py
	python code/convert_rest_to_bids.py

# -----------------------------------------------------------------------------
# Preprocessing (mne-bids-pipeline) — uses a separate venv (.venv)
# -----------------------------------------------------------------------------
PP_VENV   := .venv
PP_PIP    := $(PP_VENV)/bin/pip
MNE_BIDS  := $(PP_VENV)/bin/mne_bids_pipeline
PP_CONFIG := code/preprocessing_pipeline_conf.py
BIDS_ROOT := $(CURDIR)

.PHONY: install-preprocessing init preprocessing preprocessing_slurm preprocessing-cleanup check-pp-venv

install-preprocessing:
	$(PYTHON) -m venv $(PP_VENV)
	$(PP_PIP) install --upgrade pip
	$(PP_PIP) install mne_bids_pipeline==1.10.0

check-pp-venv:
	@test -f "$(MNE_BIDS)" || { echo "ERROR: preprocessing venv not initialized, run: make install-preprocessing"; exit 1; }

init: check-pp-venv
	#$(MNE_BIDS) --task rest1 --root-dir $(BIDS_ROOT) --deriv_root $(BIDS_ROOT)/derivatives/ --config=$(PP_CONFIG) --steps init
	#$(MNE_BIDS) --task rest2 --root-dir $(BIDS_ROOT) --deriv_root $(BIDS_ROOT)/derivatives/ --config=$(PP_CONFIG) --steps init
	$(MNE_BIDS) --task main  --root-dir $(BIDS_ROOT) --deriv_root $(BIDS_ROOT)/derivatives/ --config=$(PP_CONFIG) --steps init

preprocessing: check-pp-venv
	#$(MNE_BIDS) --task rest1 --root-dir $(BIDS_ROOT) --deriv_root $(BIDS_ROOT)/derivatives/ --config=$(PP_CONFIG) --steps preprocessing
	#$(MNE_BIDS) --task rest2 --root-dir $(BIDS_ROOT) --deriv_root $(BIDS_ROOT)/derivatives/ --config=$(PP_CONFIG) --steps preprocessing
	$(MNE_BIDS) --task main  --root-dir $(BIDS_ROOT) --deriv_root $(BIDS_ROOT)/derivatives/ --config=$(PP_CONFIG) --steps preprocessing

preprocessing_slurm:
	sbatch code/run_preprocessing.sbatch

preprocessing-cleanup:
	@echo "=== Files that will be removed ==="
	@echo ""
	@echo "-- Intermediate .fif files (keeping *_proc-clean_raw.fif) --"
	@find $(BIDS_ROOT)/derivatives/ -name "*.fif" ! -name "*_proc-clean_raw.fif" -type f
	@echo ""
	@echo "-- Preprocessing venv: $(PP_VENV) --"
	@if [ -d "$(PP_VENV)" ]; then echo "  $(PP_VENV)/ ($$(du -sh $(PP_VENV) | cut -f1))"; else echo "  (not found)"; fi
	@echo ""
	@echo "-- Pipeline cache: $(BIDS_ROOT)/derivatives/_cache --"
	@if [ -d "$(BIDS_ROOT)/derivatives/_cache" ]; then echo "  $(BIDS_ROOT)/derivatives/_cache/ ($$(du -sh $(BIDS_ROOT)/derivatives/_cache | cut -f1))"; else echo "  (not found)"; fi
	@echo ""
	@read -p "Proceed with deletion? [y/N] " confirm && [ "$$confirm" = "y" ] || { echo "Aborted."; exit 1; }
	find $(BIDS_ROOT)/derivatives/ -name "*.fif" ! -name "*_proc-clean_raw.fif" -type f -delete
	@if [ -d "$(PP_VENV)" ]; then rm -rf $(PP_VENV); echo "Removed $(PP_VENV)"; fi
	@if [ -d "$(BIDS_ROOT)/derivatives/_cache" ]; then rm -rf $(BIDS_ROOT)/derivatives/_cache; echo "Removed $(BIDS_ROOT)/derivatives/_cache"; fi
	@echo "Done."
