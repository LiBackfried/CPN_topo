#!/bin/bash
# Analysis only for the 44-to56 campaign; never submit simulation jobs here.
set -euo pipefail
export LC_ALL=C
fail() { echo "$*" >&2; exit 1; }
[[ $# == 2 ]] || fail "Usage: bash $0 L CAMPAIGN_DIRECTORY"
repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)
cd "$repo"
source N4_volume_benchmark/n4_stream_expansion_plan.sh
n4_56_stream_plan "$1"
campaign=$(cd "$2" && pwd -P)
[[ $campaign == "$repo/N4_volume_benchmark/streams56."* && -s "$campaign/jobs.tsv" ]] || fail 'Expected a streams56 campaign inside this checkout.'
scratch=${NS_SCRATCH:-/scratch/network/users/lb25v444/out_data}
[[ $scratch == /* ]] || fail 'NS_SCRATCH must be absolute.'
[[ $(awk -F '\t' -v l="$L" '$1==l && $2=="analysis" {n++} END {print n+0}' "$campaign/jobs.tsv") == 0 ]] ||
    fail "Analysis already recorded for L$L; inspect $campaign/jobs.tsv instead of resubmitting."
leaves=(); stage_count=${#segments[@]}
for batch in 1 2 3; do
    mapfile -t ids < <(awk -F '\t' -v l="$L" -v role="fresh${batch}_stage$stage_count" -v depth="$depth" \
        '$1==l && $2==role && $7==depth {print $3}' "$campaign/jobs.tsv")
    [[ ${#ids[@]} == 1 && ${ids[0]} =~ ^[0-9]+$ ]] || fail "Expected one final leaf for L$L batch $batch."
    leaves+=("${ids[0]}")
done
mapfile -t simulation_ids < <(awk -F '\t' -v l="$L" '$1==l && $2~/^fresh[1-3]_stage[1-3]$/ {print $3}' "$campaign/jobs.tsv")
[[ ${#simulation_ids[@]} == "$((3*stage_count))" ]] || fail 'Incomplete or duplicate simulation records; inspect jobs.tsv.'
declare -A seen=()
for id in "${old_ids[@]}"; do seen[$id]=1; done
for id in "${simulation_ids[@]}"; do
    [[ $id =~ ^[0-9]+$ && ! -v seen[$id] ]] || fail 'Simulation IDs must be distinct and different from old leaves.'
    seen[$id]=1
done
check_completed() {
    local root="$scratch/ns_N4_beta0p7_volume_benchmark/L$L/job_$1"
    [[ -f "$root/completed" && -f "$root/tasks" && -f "$root/lattice" &&
       $(<"$root/tasks") == 4 && $(<"$root/lattice") == "$L" ]] || fail "Wrong completed batch: $root"
}
for id in "${old_ids[@]}"; do check_completed "$id"; done
[[ -f "$scratch/$mc_group/job_$mc_id/completed" ]] || fail "Incomplete MCMC reference: $mc_id"
active=()
# Inspect intermediate stages too: a pending leaf can hide a failed ancestor.
for id in "${simulation_ids[@]}"; do
    if [[ -f "$scratch/ns_N4_beta0p7_volume_benchmark/L$L/job_$id/completed" ]]; then check_completed "$id"; else active+=("$id"); fi
done
if ((${#active[@]})); then
    query=$(IFS=,; echo "${active[*]}")
    accounting=$(sacct -X -n -P -j "$query" --format=JobIDRaw,State)
    for id in "${active[@]}"; do
        state=$(awk -F '|' -v id="$id" '$1==id {split($2,s," "); print s[1]}' <<< "$accounting")
        case $state in PENDING|RUNNING|CONFIGURING|COMPLETING|SUSPENDED) ;;
            *) fail "Simulation stage $id is not active or complete with markers (state: ${state:-unknown}); inspect it before retrying." ;;
        esac
    done
fi
pending_leaves=()
for id in "${leaves[@]}"; do
    if [[ ! -f "$scratch/ns_N4_beta0p7_volume_benchmark/L$L/job_$id/completed" ]]; then pending_leaves+=("$id"); fi
done
dependency=-; dependencies=()
if ((${#pending_leaves[@]})); then
    joined=$(IFS=:; echo "${pending_leaves[*]}"); dependency="afterok:$joined"; dependencies=("--dependency=$dependency")
fi
for name in ${!SBATCH_@}; do unset "$name"; done
response=$(NS_SCRATCH="$scratch" sbatch --parsable --export=ALL --chdir="$repo" --ntasks=1 --cpus-per-task=1 \
    --mem-per-cpu="$analysis_mem" --time="$analysis_time" "${dependencies[@]}" --output="$campaign/slurm_L${L}_analysis_%j.out" \
    N4_volume_benchmark/analyze_N4_stream_expansion_ubelix.sh --to56 "$L" "${leaves[@]}") ||
    fail "Analysis submission failed; retry only this helper. Simulations are already recorded in $campaign/jobs.tsv"
analysis=${response%%;*}; [[ $analysis =~ ^[0-9]+$ ]] || fail "Unexpected sbatch response: $response"
printf '%s\tanalysis\t%s\t%s\t%s\t-\t%s\n' "$L" "$analysis" \
    "$repo/N4_L${L}_res/streams56_p${proposals}_analysis_$analysis" "$dependency" "$depth" >> "$campaign/jobs.tsv"
echo "Queued L$L analysis $analysis: 44 old + 12 fresh streams; leaves ${leaves[*]}, MCMC $mc_id"
echo "Scheduler dependency: $dependency; records: $campaign/jobs.tsv"
