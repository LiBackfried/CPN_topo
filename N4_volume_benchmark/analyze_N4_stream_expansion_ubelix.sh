#!/bin/bash
#SBATCH --job-name=N4_stream_expansion_analysis
#SBATCH --account=gratis
#SBATCH --partition=epyc2
#SBATCH --qos=job_gratis
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem-per-cpu=8G
#SBATCH --time=12:00:00
#SBATCH --no-requeue
set -euo pipefail
fail() { echo "$*" >&2; exit 1; }
[[ $# -ge 3 && ${SLURM_JOB_ID:-} =~ ^[0-9]+$ && ${SLURM_NTASKS:-} == 1 && ${SLURM_CPUS_PER_TASK:-} == 1 ]] || fail 'Submit with sbatch: [--to32|--to44|--to56|--to72] L FRESH_LEAF_IDS...'
repo=$(git -C "${SLURM_SUBMIT_DIR:?Submit from CPN_topo.}" rev-parse --show-toplevel)
cd "$repo"
source N4_volume_benchmark/n4_stream_expansion_plan.sh
analysis_seed=20261130
if [[ $1 == --to72 ]]; then
    shift; [[ $# == 5 ]] || fail 'Expected --to72 L FOUR_FRESH_LEAF_IDS'
    n4_72_stream_plan "$1"; analysis_seed=20261211
elif [[ $1 == --to56 ]]; then
    shift; [[ $# -ge 4 ]] || fail 'Expected --to56 L THREE_FRESH_LEAF_IDS'
    n4_56_stream_plan "$1"; analysis_seed=20261209
elif [[ $1 == --to44 ]]; then
    shift; [[ $# -ge 4 ]] || fail 'Expected --to44 L THREE_FRESH_LEAF_IDS'
    n4_44_stream_plan "$1"; analysis_seed=20261207
elif [[ $1 == --to32 ]]; then
    shift; [[ $# -ge 3 ]] || fail 'Expected --to32 L FRESH_LEAF_IDS...'
    n4_32_stream_plan "$1"; analysis_seed=20261202
else
    n4_expansion_plan "$1"
fi
shift
[[ $# == "$batches" ]] || fail "Expected $batches fresh four-stream leaf IDs for L$L"
scratch=${NS_SCRATCH:-/scratch/network/users/lb25v444/out_data}
[[ $scratch == /* ]] || fail 'NS_SCRATCH must be absolute.'
declare -A seen=()
old=() fresh=()
for id in "${old_ids[@]}"; do seen[$id]=1; done
for id in "$@"; do [[ $id =~ ^[0-9]+$ && ! -v seen[$id] ]] || fail 'Fresh leaves must be distinct and different from old leaves.'; seen[$id]=1; done
for id in "${old_ids[@]}" "$@"; do
    root="$scratch/ns_N4_beta0p7_volume_benchmark/L$L/job_$id"
    [[ -f "$root/completed" && $(<"$root/tasks") == 4 && $(<"$root/lattice") == "$L" ]] || fail "Wrong completed NS input: $root"
done
for id in "${old_ids[@]}"; do old+=("$scratch/ns_N4_beta0p7_volume_benchmark/L$L/job_$id"); done
for id in "$@"; do fresh+=("$scratch/ns_N4_beta0p7_volume_benchmark/L$L/job_$id"); done
mc="$scratch/$mc_group/job_$mc_id"
[[ -f "$mc/completed" ]] || fail "Expected completed MCMC $mc_id"
module load Python SciPy-bundle matplotlib
python_exec=$(command -v python); [[ $python_exec == /* ]] || fail 'Python must resolve to an absolute path.'
export LC_ALL=C MPLBACKEND=Agg OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 NUMEXPR_NUM_THREADS=1
"$python_exec" -c 'import numpy, scipy, matplotlib'
mkdir -p "$repo/N4_L${L}_res"
results=$(cd "$repo/N4_L${L}_res" && pwd -P)
[[ $results == "$repo/N4_L${L}_res" ]] || fail 'Results must resolve inside their volume directory.'
output="$results/streams${total_count}_p${proposals}_analysis_$SLURM_JOB_ID"
counts=(8 12 16); if ((total_count==32)); then counts=(8 16 24); fi
if ((total_count==44)); then counts=(8 16 24 32); fi
if ((total_count==56)); then counts=(8 16 24 32 44); fi
if ((total_count==72)); then counts=(8 16 24 32 44 56); fi
srun --export=ALL --ntasks=1 --cpus-per-task=1 "$python_exec" -u N4_volume_benchmark/analyze_stream_expansion.py \
    --old "${old[@]}" --fresh "${fresh[@]}" --mcmc "$mc" --output "$output" \
    --lattice "$L" --proposals "$proposals" --updates "$depth" --expected-old "$old_count" --expected-fresh "$fresh_count" \
    --reference-beta "$reference_beta" --targets "${targets[@]}" --depths "${depths[@]}" \
    --bootstrap 200 --joint-draws 1000 --stream-orderings 4 --subset-counts "${counts[@]}" --seed "$analysis_seed"
git rev-parse HEAD > "$output/git_revision.txt"
echo "Completed L$L expanded-stream analysis: $output"
