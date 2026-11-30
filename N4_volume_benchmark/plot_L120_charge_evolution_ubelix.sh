#!/bin/bash
#SBATCH --job-name=N4L120_Qdepth
#SBATCH --account=gratis
#SBATCH --partition=epyc2
#SBATCH --qos=job_gratis
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem-per-cpu=8G
#SBATCH --time=04:00:00
#SBATCH --output=N4_L120_charge_evolution_%j.log
#SBATCH --no-requeue
set -euo pipefail
fail() { echo "$*" >&2; exit 1; }
[[ $# == 0 && ${SLURM_JOB_ID:-} =~ ^[0-9]+$ && ${SLURM_NTASKS:-} == 1 && ${SLURM_CPUS_PER_TASK:-} == 1 ]] || fail 'Submit this file with sbatch from CPN_topo.'
repo=$(git -C "${SLURM_SUBMIT_DIR:?Submit from CPN_topo.}" rev-parse --show-toplevel)
cd "$repo"
selection="$repo/N4_L120_res/proposals172800_24streams_analysis_23615831"
[[ -f "$selection/completed" && -s "$selection/proposal_comparison/inputs.json" ]] || fail 'Expected completed expanded analysis 23615831.'
scratch=${VOLUME_DATA_ROOT:-${NS_SCRATCH:-/scratch/network/users/lb25v444/out_data}}
[[ $scratch == /* && -d $scratch ]] || fail 'Expected an absolute scratch out_data root.'
module load Python SciPy-bundle matplotlib
python_exec=$(command -v python)
[[ $python_exec == /* ]] || fail 'Python must resolve to an absolute path.'
export LC_ALL=C MPLBACKEND=Agg OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 NUMEXPR_NUM_THREADS=1
"$python_exec" -c 'import numpy, scipy, matplotlib'
output="$repo/N4_L120_res/charge_evolution/job_$SLURM_JOB_ID"
[[ ! -e $output ]] || fail "Refusing to overwrite $output"
extra=()
if [[ -v CHARGE_COOLING_STEP ]]; then
    [[ $CHARGE_COOLING_STEP =~ ^[0-9]+$ ]] || fail 'CHARGE_COOLING_STEP must be nonnegative cooling sweeps.'
    extra+=(--cooling-step "$CHARGE_COOLING_STEP")
fi
srun --export=ALL --ntasks=1 --cpus-per-task=1 "$python_exec" -u N4_volume_benchmark/plot_L120_charge_evolution.py analyze \
    --comparison "$selection/proposal_comparison/inputs.json" --scratch-root "$scratch" --output "$output" "${extra[@]}"
git rev-parse HEAD > "$output/git_revision.txt"
echo "Charge-versus-depth plots and compact replot data: $output"
