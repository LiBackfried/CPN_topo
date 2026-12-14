#!/bin/bash
# Reweight saved streams on the common seven-beta grid; no new simulations.
#SBATCH --job-name=N4_common_beta
#SBATCH --account=gratis
#SBATCH --partition=epyc2
#SBATCH --qos=job_gratis
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=16G
#SBATCH --time=12:00:00
#SBATCH --no-requeue
set -euo pipefail
fail() { echo "$*" >&2; exit 1; }
[[ $# == 1 && ${SLURM_JOB_ID:-} =~ ^[0-9]+$ && ${SLURM_NTASKS:-} == 1 && ${SLURM_CPUS_PER_TASK:-} == 1 ]] ||
    fail "Submit from CPN_topo with sbatch $0 {90|120-high|120-baseline}."
repo=$(git -C "${SLURM_SUBMIT_DIR:?Submit from CPN_topo.}" rev-parse --show-toplevel)
cd "$repo"
source N4_volume_benchmark/n4_stream_expansion_plan.sh
seed=20261211
case $1 in
    90)
        n4_72_stream_plan 90
        ids=("${old_ids[@]}" 24881404 24881405 24881406 24881407)
        ;;
    120-high)
        n4_72_stream_plan 120
        ids=("${old_ids[@]}" 24881411 24881414 24881417 24994626)
        ;;
    120-baseline)
        L=120 proposals=86400 depth=300000 total_count=24 seed=20261118
        ids=(22885157 22904262 22904264 23350703 23350705 23350707)
        ;;
    *) fail 'Choose 90, 120-high, or 120-baseline.' ;;
esac

scratch=${NS_SCRATCH:-/scratch/network/users/lb25v444/out_data}
[[ $scratch == /* ]] || fail 'NS_SCRATCH must be absolute.'
roots=()
for id in "${ids[@]}"; do
    root="$scratch/ns_N4_beta0p7_volume_benchmark/L$L/job_$id"
    [[ -f "$root/completed" && -f "$root/tasks" && -f "$root/lattice" &&
       $(<"$root/tasks") == 4 && $(<"$root/lattice") == "$L" ]] || fail "Wrong completed batch: $root"
    roots+=("$root")
done
((4*${#roots[@]}==total_count)) || fail 'Wrong number of selected leaves.'

module load Python SciPy-bundle matplotlib
python_bin=$(command -v python)
[[ $python_bin == /* ]] || fail 'Python must resolve to an absolute path.'
export LC_ALL=C OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 MPLBACKEND=Agg
unset SLURM_MEM_PER_CPU SLURM_MEM_PER_GPU
"$python_bin" -c 'import matplotlib, numpy, scipy'
out="$repo/N4_L${L}_res/common_betas${total_count}_p${proposals}_analysis_$SLURM_JOB_ID"
mkdir "$out"
srun --ntasks=1 --cpus-per-task=1 --export=ALL "$python_bin" -u N4_volume_benchmark/scan_volume_betas.py "${roots[@]}" \
    --output "$out" --expected-lattice "$L" --expected-stoc "$proposals" \
    --expected-chains "$total_count" --expected-available-chains "$total_count" --expected-depth "$depth" \
    --preserve-run-order --bootstrap 200 --seed "$seed"
git rev-parse HEAD > "$out/git_revision.txt"
printf 'Completed common-beta reweighting of the existing NS histories.\n' > "$out/completed"
echo "Completed $out"
