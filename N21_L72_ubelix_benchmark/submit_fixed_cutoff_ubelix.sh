#!/bin/bash
# Select saved production starts, then run matched fixed-cutoff chains.
set -euo pipefail
export LC_ALL=C
fail() { echo "$*" >&2; exit 1; }
[[ $# -le 1 ]] || fail "Usage: bash $0 [PRODUCTION_SCRATCH_CAMPAIGN]"
repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)
setup="$repo/N21_L72_ubelix_benchmark"
scratch=${NS_SCRATCH:-/scratch/network/users/lb25v444/out_data}
production=$(cd "${1:-$scratch/ns_N21_L72_production.FxkyaWbN}" && pwd -P)
binary="$repo/cpn_ns_fixed_N21"
[[ $scratch == /* && -r $production/jobs.tsv && -x $binary ]] ||
    fail 'Expected the production campaign manifest and cpn_ns_fixed_N21. Run build_N21_ubelix.sh fixed-cutoff first.'
command -v sbatch >/dev/null || fail 'Run this driver on UBELIX.'
module purge
module load OpenSSL/1.1
info=$("$binary" 2>&1 || true)
grep -Fxq 'Compiled with N = 21' <<< "$info"
grep -Fq 'START_CONFIGURATION [ENERGY_DENSITY_CUTOFF]' <<< "$info"

mkdir -p "$scratch" "$repo/N21_benchmark_results"
campaign=$(mktemp -d "$scratch/ns_N21_L72_fixed_cutoff.XXXXXXXX")
snapshot="$campaign/snapshot"
mkdir -p "$snapshot"/{utils,N4_volume_benchmark}
cp "$setup/"{fixed_cutoff_ubelix.sh,fixed_cutoff.py,analyze_mcmc.py,summarize.py} "$snapshot/"
cp "$repo/analyze_nested_sampling.py" "$snapshot/"
cp "$repo/utils/"{cpn_io.py,mcmc.py,nest_sampl.py} "$snapshot/utils/"
cp "$repo/N4_volume_benchmark/scan_depth.py" "$snapshot/N4_volume_benchmark/"
cp "$binary" "$snapshot/"
if [[ -r $binary.build_info.txt ]]; then cp "$binary.build_info.txt" "$snapshot/build_info.txt"; fi
awk '
    $1=="num_ns_meas" {print $1,8001; next}
    $1=="num_single_site_stoc_upd" {print $1,31000; next}
    $1=="num_cool_step" {print $1,25; next}
    $1=="start" {print $1,2; next}
    {print}
' "$setup/input.template" > "$snapshot/probe.input"
(cd "$snapshot"; sha256sum ./*.sh ./*.py probe.input utils/*.py N4_volume_benchmark/*.py cpn_ns_fixed_N21 > sources.sha256)

for name in ${!SBATCH_@}; do unset "$name"; done
cd "$repo"
submit() {
    local id
    id=$(sbatch --parsable --export=ALL --chdir="$campaign" \
        --output="$campaign/slurm_%j.out" --error="$campaign/slurm_%j.err" "$@") || return 1
    id=${id%%;*}
    [[ $id =~ ^[1-9][0-9]*$ ]] || return 1
    printf '%s\n' "$id"
}
echo "Campaign: $campaign"
worker="$snapshot/fixed_cutoff_ubelix.sh"
prep=$(submit --ntasks=1 --mem-per-cpu=4G --time=00:45:00 --job-name=N21_cut_prepare \
    "$worker" prepare "$campaign" "$production") || fail "Preparation submission failed in $campaign"
echo "$prep" > "$campaign/preparation_job_id.txt"
printf 'cutoff\tsweeps\tjob_id\n' > "$campaign/jobs.tsv"
jobs=()
for cut in {0..2}; do
    for sweeps in 4 8; do
        job=$(submit --ntasks=4 --mem-per-cpu=2G --time=02:00:00 --job-name="N21_cut${cut}_or$sweeps" \
            --dependency="afterok:$prep" "$worker" run "$campaign" "$cut" "$sweeps") ||
            fail "Run submission failed. Existing jobs are in $campaign/jobs.tsv"
        jobs+=("$job")
        printf '%s\t%s\t%s\n' "$cut" "$sweeps" "$job" >> "$campaign/jobs.tsv"
    done
done
parents=$(IFS=:; echo "${jobs[*]}")
analysis=$(submit --ntasks=1 --mem-per-cpu=4G --time=01:00:00 --job-name=N21_cut_analysis \
    --dependency="afterok:$parents" "$worker" analyze "$campaign") ||
    fail "Analysis submission failed. Existing jobs are in $campaign/jobs.tsv"
echo "$analysis" > "$campaign/analysis_job_id.txt"
echo "Preparation $prep. Simulations: ${jobs[*]}. Dependent analysis: $analysis."
echo "Worktree results: $repo/N21_benchmark_results/fixed_cutoff_$analysis"
printf 'sacct -j %s,%s,%s --format=JobID,JobName,State,ExitCode,Elapsed,AllocCPUS,MaxRSS\n' \
    "$prep" "${parents//:/,}" "$analysis"
