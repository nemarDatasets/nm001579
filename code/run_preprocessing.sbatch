#!/bin/bash
#SBATCH --job-name=highspeed_preprocessing
#SBATCH --output=/zi/home/simon.kern/slurmlogs/slurm_%x_%A-%a.out
#SBATCH --error=/zi/home/simon.kern/slurmlogs/slurm_%x_%A-%a.err
#SBATCH --time=05:00:00
#SBATCH --mem=32G
#SBATCH --cpus-per-task=8
#SBATCH --array=1-30

# initialize institute specific variables.
# you likely have to remove this line on your machine
source ~/Nextcloud/ZI/misc/setup_slurm.sh

TASKS=(main)
TASK_IDX=$(( (SLURM_ARRAY_TASK_ID - 1) / 30 ))
SUBJECT_IDX=$(( (SLURM_ARRAY_TASK_ID - 1) % 30 + 1 ))
TASK=${TASKS[$TASK_IDX]}
SUBJECT=$(printf "%02d" $SUBJECT_IDX)

# Resolve BIDS_ROOT from this script's location (script lives in <BIDS_ROOT>/code/)
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
BIDS_ROOT="${BIDS_ROOT:-$(dirname "$SCRIPT_DIR")}"

mne_bids_pipeline --task "$TASK" --root-dir "$BIDS_ROOT" --deriv_root "$BIDS_ROOT/derivatives/" --config="$SCRIPT_DIR/preprocessing_pipeline_conf.py" --steps preprocessing --subject "$SUBJECT"
