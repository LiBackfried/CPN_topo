#!/bin/bash
# Submit analysis only, reading the already accepted replacement from records.
set -euo pipefail
export LC_ALL=C
fail() { echo "$*" >&2; exit 1; }
[[ $# == 0 ]] || fail "Usage: bash $0"
repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)
cd "$repo"
scratch=${NS_SCRATCH:-/scratch/network/users/lb25v444/out_data}
[[ $scratch == /* ]] || fail 'NS_SCRATCH must be absolute.'
recovery="$repo/N4_volume_benchmark/stream_expansion.tNmGFo/L90_nodefail_24165974_recovery"
[[ -s "$recovery/jobs.tsv" ]] || fail "Missing recovery records: $recovery/jobs.tsv"
[[ $(awk -F '\t' '$1=="analysis" {n++} END {print n+0}' "$recovery/jobs.tsv") == 0 ]] ||
    fail "Analysis already recorded; inspect $recovery/jobs.tsv instead of resubmitting."
mapfile -t replacements < <(awk -F '\t' '$1=="replacement" {print $2}' "$recovery/jobs.tsv")
[[ ${#replacements[@]} == 1 && ${replacements[0]} =~ ^[0-9]+$ ]] || fail 'Expected one recorded replacement job.'
replacement=${replacements[0]}
check_completed() {
    local root="$scratch/ns_N4_beta0p7_volume_benchmark/L90/job_$1"
    [[ -f "$root/completed" && -f "$root/lattice" && -f "$root/tasks" &&
       $(<"$root/lattice") == 90 && $(<"$root/tasks") == 4 ]] || fail "Wrong completed batch: $root"
}
for id in 24165975 24165976; do check_completed "$id"; done
dependencies=(); dependency=-
if [[ -f "$scratch/ns_N4_beta0p7_volume_benchmark/L90/job_$replacement/completed" ]]; then
    check_completed "$replacement"
else
    # Old completed jobs may have left slurmctld's dependency retention window.
    # Only the active replacement needs a scheduler dependency.
    accounting=$(sacct -X -n -P -j "$replacement" --format=JobIDRaw,State)
    state=$(awk -F '|' -v id="$replacement" '$1==id {split($2,s," "); print s[1]}' <<< "$accounting")
    case $state in PENDING|RUNNING|CONFIGURING|COMPLETING|SUSPENDED) ;;
        *) fail "Replacement $replacement is not active or complete with markers (state: ${state:-unknown})." ;;
    esac
    dependency="afterok:$replacement"; dependencies=("--dependency=$dependency")
fi
printf -v retry 'env NS_SCRATCH=%q bash %q' "$scratch" "$repo/N4_volume_benchmark/retry_L90_recovery_analysis_ubelix.sh"
printf '%s\n' "$retry" > "$recovery/retry_analysis.txt"
for name in ${!SBATCH_@}; do unset "$name"; done
response=$(NS_SCRATCH="$scratch" sbatch --parsable --export=ALL --chdir="$repo" --ntasks=1 --cpus-per-task=1 \
    --mem-per-cpu=8G --time=08:00:00 "${dependencies[@]}" --output="$recovery/slurm_analysis_%j.out" \
    N4_volume_benchmark/analyze_N4_stream_expansion_ubelix.sh 90 "$replacement" 24165975 24165976) ||
    fail "Analysis submission failed; simulation $replacement is already submitted. Retry only this analysis helper."
analysis=${response%%;*}; [[ $analysis =~ ^[0-9]+$ ]] || fail "Unexpected sbatch response: $response"
printf 'analysis\t%s\t%s\t%s\t-\t210000\n' "$analysis" \
    "$repo/N4_L90_res/streams24_p48600_analysis_$analysis" "$dependency" >> "$recovery/jobs.tsv"
echo "Queued analysis $analysis: replacement $replacement plus completed batches 24165975 24165976; total 24 streams, MCMC 22635137"
echo "Scheduler dependency: $dependency; records: $recovery/jobs.tsv"
