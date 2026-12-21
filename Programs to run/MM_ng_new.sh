#!/bin/bash -l
#SBATCH --job-name=hiv_synthesis_MM_ng
#SBATCH --account=allusers
#SBATCH --qos=1cpu72h
#SBATCH --array=1-100
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --time=72:00:00
#SBATCH --mem=40G
#SBATCH --gres=tmpfs:200G
#SBATCH --output=/dev/null
#SBATCH --error=/dev/null

# Submit once from your home directory with:
# sbatch hiv_synthesis_array.slurm
# To allow only 10 runs at a time, use --array=1-100%10 above.
# Resources and the time limit above apply to EACH run.
# Array runs discard SAS logs, listings, and Slurm stdout/stderr.
# Permanent SAS datasets are still saved in output_dir below.
# Use your single-job script when diagnostic files are wanted.
set -e

module purge
module load ucl-stack/2026-07
module load default-modules/2026-07
module load sas

cd "${SLURM_SUBMIT_DIR:?}"

# Use the exact filename of your working SAS program on Myriad.
sas_file="$HOME/hiv_synthesis_mm11Dec2026.sas"

# This must match the active LIBNAME A statement in your SAS file.
output_dir="/home/rmjllob/Scratch/MM_11Dec2026_ng_allusers"

run_id="${SLURM_ARRAY_JOB_ID:?}_${SLURM_ARRAY_TASK_ID:?}"
work_dir="${TMPDIR:?}/sas_work_${run_id}"

# Your SAS code reads this prefix from the second SYSPARM token.
# Encode the individual Slurm job ID in hexadecimal to keep it short.
# The final dataset name has up to 24 further characters, so allow 8 here.
printf -v run_prefix 'j%x' "${SLURM_JOB_ID:?}"
if (( ${#run_prefix} > 8 )); then
    echo "ERROR: Output prefix exceeds the SAS dataset-name budget." >&2
    exit 1
fi

if [[ ! -r "$sas_file" ]]; then
    echo "ERROR: Cannot read SAS program: $sas_file" >&2
    exit 1
fi

mkdir -p "$output_dir" "$work_dir"

# CPUCOUNT=4 matches the OPTIONS statement in the supplied SAS source.
# RSASUSER allows concurrent read-only access to the shared SASUSER profile.
# Random-seed selection is still controlled by your SAS source.
srun sas \
    -sysin "$sas_file" \
    -sysparm "$output_dir $run_prefix" \
    -noterminal \
    -rsasuser \
    -cpucount "$SLURM_CPUS_PER_TASK" \
    -memsize 12G \
    -work "$work_dir" \
    -log /dev/null \
    -print /dev/null
