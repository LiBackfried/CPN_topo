#!/bin/bash
# Submit six fresh four-stream jobs and one dependent analysis.
set -euo pipefail
export LC_ALL=C
fail() { echo "$*" >&2; exit 1; }
[[ $# == 0 ]] || fail "Usage: bash $0"
repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)
setup="$repo/N21_L72_ubelix_benchmark"
scratch=${NS_SCRATCH:-/scratch/network/users/lb25v444/out_data}
executable=${NS_EXECUTABLE:-$repo/cpn_ns_N21}
[[ $scratch == /* && $executable == /* && -x $executable ]] ||
    fail 'Use absolute scratch and binary paths and build cpn_ns_N21 first.'
command -v sbatch >/dev/null || fail 'Run this driver on UBELIX.'
module purge
module load OpenSSL/1.1
info=$("$executable" 2>&1 || true)
grep -Fxq 'Compiled with N = 21' <<< "$info" || fail 'Expected an N=21 executable.'
grep -aFq '#NS loop wall time:' "$executable" || fail 'Use build_N21_ubelix.sh ns for the timed NS executable.'

mkdir -p "$scratch" "$repo/N21_benchmark_results"
campaign=$(mktemp -d "$scratch/ns_N21_L72_production.XXXXXXXX")
snapshot="$campaign/snapshot"
mkdir -p "$snapshot"/{utils,N4_volume_benchmark}
cp "$setup/"{run_ubelix.sh,analyze_production_ubelix.sh,summarize.py,input.template} "$snapshot/"
cp "$repo/analyze_nested_sampling.py" "$snapshot/"
cp "$repo/utils/"*.py "$snapshot/utils/"
cp "$repo/N4_volume_benchmark/"{scan_depth.py,plot_L120_charge_evolution.py,export_charge_moments.py} \
    "$snapshot/N4_volume_benchmark/"
cp "$executable" "$snapshot/cpn_ns_N21"
if [[ -r $executable.build_info.txt ]]; then cp "$executable.build_info.txt" "$snapshot/build_info.txt"; fi
sha256sum "$snapshot/cpn_ns_N21" > "$snapshot/executable.sha256"
(cd "$snapshot"; sha256sum ./*.sh ./*.py input.template utils/*.py N4_volume_benchmark/*.py > scripts.sha256)

manifest="$campaign/jobs.tsv"
printf 'proposals\tupdates\tseed_base\tjob_id\tjob_directory\n' > "$manifest"
for name in ${!SBATCH_@}; do unset "$name"; done
cd "$repo"
echo "Campaign: $campaign"
jobs=()
for batch in {1..6}; do
    job=$(sbatch --parsable --export=ALL --chdir="$campaign" --ntasks=4 --cpus-per-task=1 \
        --mem-per-cpu=2G --time=06:00:00 --job-name="N21_L72_NS_$batch" \
        --output="$campaign/slurm_%j.out" --error="$campaign/slurm_%j.err" \
        "$snapshot/run_ubelix.sh" 31000 5000 auto "$campaign" long-prior) ||
        fail "Simulation submission failed. See $manifest for jobs already submitted."
    job=${job%%;*}
    [[ $job =~ ^[1-9][0-9]*$ ]] || fail "Unexpected sbatch response: $job"
    jobs+=("$job")
    printf '31000\t5000\t%s\t%s\t%s\n' "$((300000000 + 4*job))" "$job" "$campaign/job_$job" >> "$manifest"
    echo "Submitted $job for batch $batch of 6, four streams."
done
parents=$(IFS=:; echo "${jobs[*]}")
analysis=$(sbatch --parsable --export=ALL --chdir="$campaign" --dependency="afterok:$parents" \
    --output="$campaign/analysis_%j.out" --error="$campaign/analysis_%j.err" \
    "$snapshot/analyze_production_ubelix.sh" "$campaign") ||
    fail "Analysis submission failed. Simulation jobs are in $manifest."
analysis=${analysis%%;*}
[[ $analysis =~ ^[1-9][0-9]*$ ]] || fail "Unexpected analysis job response: $analysis"
output="$repo/N21_benchmark_results/production_$analysis"
printf '%s\n' "$analysis" > "$campaign/analysis_job_id.txt"
printf '%s\n' "$output" > "$campaign/analysis_output.txt"
echo "Dependent analysis $analysis. Worktree results: $output"
printf 'sacct -j %s,%s --format=JobID,JobName,State,ExitCode,Elapsed,AllocCPUS,MaxRSS\n' \
    "${parents//:/,}" "$analysis" | tee "$campaign/check_command.txt"
