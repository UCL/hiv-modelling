#!/bin/bash -l
#SBATCH --job-name=hiv_synthesis.sas
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --time=01:00:00
#SBATCH --mem=16G
#SBATCH --gres=tmpfs:20G
#SBATCH --output=hiv_synthesis_%j.out
#SBATCH --error=hiv_synthesis_%j.err

# Example resource requests: adjust to the needs of your simulation.
set -e

# Initialise the Myriad-ng software environment.
module purge
module load ucl-stack/2026-07
module load default-modules/2026-07

# Check "module avail sas" on Myriad-ng before submitting.
# Replace "sas" with the full available module name if required.
module load sas

# Submit from the directory containing hiv_synthesis.sas.
cd "${SLURM_SUBMIT_DIR:?}"

# Temporary SAS WORK data use the local space requested above.
mkdir -p "${TMPDIR:?}/sas_work"

# Run one SAS process. Keep this as the final command so its status
# is returned to Slurm. Permanent outputs must be saved outside WORK.
srun sas \
    -sysin hiv_synthesis.sas \
    -noterminal \
    -cpucount 1 \
    -memsize 12G \
    -work "$TMPDIR/sas_work" \
    -log "hiv_synthesis_${SLURM_JOB_ID}.log" \
    -print "hiv_synthesis_${SLURM_JOB_ID}.lst"
