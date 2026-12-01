#!/bin/bash
# Submit only the 32-stream analysis, using the recorded replacement leaf.
set -euo pipefail
export LC_ALL=C
fail() { echo "$*" >&2; exit 1; }
[[ $# == 0 ]] || fail "Usage: bash $0"
repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)
cd "$repo"
scratch=${NS_SCRATCH:-/scratch/network/users/lb25v444/out_data}
[[ $scratch == /* ]] || fail 'NS_SCRATCH must be absolute.'
recovery="$repo/N4_volume_benchmark/stream_expansion.tNmGFo/L120_nodefail_24165980_recovery"
[[ -s "$recovery/jobs.tsv" ]] || fail "Missing recovery records: $recovery/jobs.tsv"
[[ $(awk -F '\t' '$1=="analysis" {n++} END {print n+0}' "$recovery/jobs.tsv") == 0 ]] ||
    fail "Analysis already recorded; inspect $recovery/jobs.tsv instead of resubmitting."
mapfile -t replacements < <(awk -F '\t' '$1=="replacement" {print $2}' "$recovery/jobs.tsv")
[[ ${#replacements[@]} == 1 && ${replacements[0]} =~ ^[0-9]+$ ]] || fail 'Expected one recorded replacement job.'
replacement=${replacements[0]}
check_completed() {
    local root="$scratch/ns_N4_beta0p7_volume_benchmark/L120/job_$1"
    [[ -f "$root/completed" && -f "$root/lattice" && -f "$root/tasks" &&
       $(<"$root/lattice") == 120 && $(<"$root/tasks") == 4 ]] || fail "Wrong completed batch: $root"
}
check_completed 24165984
dependencies=(); dependency=-
if [[ -f "$scratch/ns_N4_beta0p7_volume_benchmark/L120/job_$replacement/completed" ]]; then
    check_completed "$replacement"
else
    accounting=$(sacct -X -n -P -j "$replacement" --format=JobIDRaw,State)
    state=$(awk -F '|' -v id="$replacement" '$1==id {split($2,s," "); print s[1]}' <<< "$accounting")
    case $state in PENDING|RUNNING|CONFIGURING|COMPLETING|SUSPENDED) ;;
        *) fail "Replacement $replacement is not active or complete with markers (state: ${state:-unknown})." ;;
    esac
    dependency="afterok:$replacement"; dependencies=("--dependency=$dependency")
fi
printf -v retry 'env NS_SCRATCH=%q bash %q' "$scratch" "$repo/N4_volume_benchmark/retry_L120_recovery_analysis_ubelix.sh"
printf '%s\n' "$retry" > "$recovery/retry_analysis.txt"
for name in ${!SBATCH_@}; do unset "$name"; done
response=$(NS_SCRATCH="$scratch" sbatch --parsable --export=ALL --chdir="$repo" --ntasks=1 --cpus-per-task=1 \
    --mem-per-cpu=8G --time=12:00:00 "${dependencies[@]}" --output="$recovery/slurm_analysis_%j.out" \
    N4_volume_benchmark/analyze_N4_stream_expansion_ubelix.sh 120 "$replacement" 24165984) ||
    fail "Analysis submission failed; simulation $replacement is already submitted. Retry only this analysis helper."
analysis=${response%%;*}; [[ $analysis =~ ^[0-9]+$ ]] || fail "Unexpected sbatch response: $response"
printf 'analysis\t%s\t%s\t%s\t-\t-\t300000\n' "$analysis" \
    "$repo/N4_L120_res/streams32_p172800_analysis_$analysis" "$dependency" >> "$recovery/jobs.tsv"
echo "Queued analysis $analysis: replacement $replacement plus completed batch 24165984; total 32 streams, MCMC 22780263"
echo "Scheduler dependency: $dependency; records: $recovery/jobs.tsv"
