#!/bin/bash
# Analysis only: completed jobs are checked on disk, not used as dependencies.
set -euo pipefail
export LC_ALL=C
fail() { echo "$*" >&2; exit 1; }
[[ $# == 2 ]] || fail "Usage: bash $0 L CAMPAIGN_DIRECTORY"
repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)
cd "$repo"
source N4_volume_benchmark/n4_stream_expansion_plan.sh
n4_32_stream_plan "$1"
campaign=$(cd "$2" && pwd -P)
[[ $campaign == "$repo/N4_volume_benchmark/streams32."* && -s "$campaign/jobs.tsv" ]] || fail 'Expected a streams32 campaign directory inside this checkout.'
scratch=${NS_SCRATCH:-/scratch/network/users/lb25v444/out_data}
[[ $scratch == /* ]] || fail 'NS_SCRATCH must be absolute.'
[[ $(awk -F '\t' -v l="$L" '$1==l && $2=="analysis" {n++} END {print n+0}' "$campaign/jobs.tsv") == 0 ]] ||
    fail "Analysis already recorded for L$L; inspect $campaign/jobs.tsv instead of resubmitting."
mapfile -t leaves < <(awk -F '\t' -v l="$L" '$1==l && ($2=="fresh1" || $2=="fresh2") {print $3}' "$campaign/jobs.tsv")
[[ ${#leaves[@]} == 2 && ${leaves[0]} =~ ^[0-9]+$ && ${leaves[1]} =~ ^[0-9]+$ && ${leaves[0]} != "${leaves[1]}" ]] || fail 'Expected two distinct fresh batch IDs.'
check_completed() {
    local root="$scratch/ns_N4_beta0p7_volume_benchmark/L$L/job_$1"
    [[ -f "$root/completed" && -f "$root/tasks" && -f "$root/lattice" &&
       $(<"$root/tasks") == 4 && $(<"$root/lattice") == "$L" ]] || fail "Wrong completed batch: $root"
}
for id in "${old_ids[@]}"; do check_completed "$id"; done
active=()
for id in "${leaves[@]}"; do
    if [[ -f "$scratch/ns_N4_beta0p7_volume_benchmark/L$L/job_$id/completed" ]]; then check_completed "$id"; else active+=("$id"); fi
done
dependency=-; dependencies=()
if ((${#active[@]})); then
    joined=$(IFS=:; echo "${active[*]}"); ids=$(IFS=,; echo "${active[*]}")
    accounting=$(sacct -X -n -P -j "$ids" --format=JobIDRaw,State)
    for id in "${active[@]}"; do
        state=$(awk -F '|' -v id="$id" '$1==id {split($2,s," "); print s[1]}' <<< "$accounting")
        case $state in PENDING|RUNNING|CONFIGURING|COMPLETING|SUSPENDED) ;;
            *) fail "Fresh job $id is not active or complete with markers (state: ${state:-unknown}); inspect it before retrying." ;;
        esac
    done
    dependency="afterok:$joined"; dependencies=("--dependency=$dependency")
fi
for name in ${!SBATCH_@}; do unset "$name"; done
response=$(NS_SCRATCH="$scratch" sbatch --parsable --export=ALL --chdir="$repo" --ntasks=1 --cpus-per-task=1 \
    --mem-per-cpu=8G --time="$analysis_time" "${dependencies[@]}" --output="$campaign/slurm_L${L}_analysis_%j.out" \
    N4_volume_benchmark/analyze_N4_stream_expansion_ubelix.sh --to32 "$L" "${leaves[@]}") ||
    fail "Analysis submission failed; retry only this helper. Simulation jobs are already recorded in $campaign/jobs.tsv"
analysis=${response%%;*}; [[ $analysis =~ ^[0-9]+$ ]] || fail "Unexpected sbatch response: $response"
printf '%s\tanalysis\t%s\t%s\t%s\t-\t%s\n' "$L" "$analysis" \
    "$repo/N4_L${L}_res/streams32_p${proposals}_analysis_$analysis" "$dependency" "$depth" >> "$campaign/jobs.tsv"
echo "Queued L$L analysis $analysis: 24 old + 8 fresh streams; leaves ${leaves[*]}, MCMC $mc_id"
echo "Scheduler dependency: $dependency; records: $campaign/jobs.tsv"
