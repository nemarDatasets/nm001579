#!/bin/bash
#SBATCH --job-name=meg_maxfilter
#SBATCH --output=<SLURM_LOG_DIR>/slurm_%x_%A-%a.out
#SBATCH --error=<SLURM_LOG_DIR>/slurm_%x_%A-%a.err
#SBATCH --time=04:00:00
#SBATCH --mem=32G
#SBATCH --cpus-per-task=4
#SBATCH --array=1-30

source "${SETUP_SLURM_SCRIPT:-<PATH_TO_DATA>/setup_slurm.sh}"

SUBJECT=$(printf "%02d" ${SLURM_ARRAY_TASK_ID})

python run_maxfilter.py --subject ${SUBJECT}
