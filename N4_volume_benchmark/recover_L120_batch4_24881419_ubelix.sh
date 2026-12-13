#!/bin/bash
# Recover the final two stages of this specific 72-stream batch.
set -euo pipefail
export LC_ALL=C
fail() { echo "$*" >&2; exit 1; }
[[ $# == 1 && ( $1 == --check || $1 == --submit ) ]] || fail "Usage: bash $0 --check|--submit"
mode=$1
repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)
cd "$repo"
source N4_volume_benchmark/n4_stream_expansion_plan.sh
n4_72_stream_plan 120
campaign="$repo/N4_volume_benchmark/streams72.9GBhYW"
recovery="$campaign/L120_batch4_24881419_recovery"
scratch=${NS_SCRATCH:-/scratch/network/users/lb25v444/out_data}
[[ $scratch == /* && -s "$campaign/jobs.tsv" ]] || fail 'Expected absolute scratch and the original campaign manifest.'
base="$scratch/ns_N4_beta0p7_volume_benchmark/L120"
parent="$base/job_24881418"
original_leaves=(24881411 24881414 24881417)
original_branches=(24881409 24881410 24881411 24881412 24881413 24881414 24881415 24881416 24881417)
[[ ! -e $recovery ]] || fail "Recovery already attempted. Inspect $recovery/jobs.tsv."
jobs=$(IFS=,; echo "${original_branches[*]},24881418,24881419,24881420,24881421")
accounting=$(sacct -X -n -P -j "$jobs" --format=JobIDRaw,State,ExitCode)
printf '%s\n' "$accounting"
declare -A states=() codes=()
while IFS='|' read -r id state code rest; do
    [[ $id =~ ^[0-9]+$ ]] || continue
    states[$id]=${state%% *}
    codes[$id]=$code
done <<< "$accounting"
[[ ${states[24881418]:-} == COMPLETED && ${codes[24881418]:-} == 0:0 ]] || fail 'Stage 1 must have completed successfully.'
[[ ${states[24881419]:-} == FAILED ]] || fail 'Stage 2 must be recorded as FAILED.'
for id in 24881420 24881421; do
    case ${states[$id]:-} in PENDING|CANCELLED) ;; *) fail "Original downstream job $id must be pending or cancelled." ;; esac
done
[[ ! -e "$base/job_24881419/completed" && ! -e "$base/job_24881420/completed" &&
   ! -e "$repo/N4_L120_res/streams72_p172800_analysis_24881421/completed" ]] ||
    fail 'An original downstream job has a completion marker; reconcile the records first.'

check_completed() {
    local root="$base/job_$1"
    [[ -f "$root/completed" && -f "$root/lattice" && -f "$root/tasks" &&
       $(<"$root/lattice") == 120 && $(<"$root/tasks") == 4 ]] || fail "Wrong completed batch: $root"
}
check_completed 24881418
[[ -x "$parent/cpn_ns_N4" ]] || fail "Missing saved binary: $parent/cpn_ns_N4"
for run in 0 1 2 3; do
    leaf="$parent/run_$run"
    [[ ! -e "$leaf/parent_run" ]] || fail "Expected a fresh stage-1 history: $leaf"
    for file in input.conf dati.dat topo.dat acceptance_rate.dat log.dat live_energy.dat rng_state.dat; do
        [[ -s "$leaf/$file" ]] || fail "Missing history or checkpoint: $leaf/$file"
    done
    grep -Fxq 'Theory: 2d CP^{N-1} model with N = 4' "$leaf/log.dat" || fail "Expected N=4 history: $leaf"
    for ((i=0;i<50;i++)); do
        [[ -s "$leaf/conf.dat_live_$i" ]] || fail "Missing live configuration: $leaf/conf.dat_live_$i"
    done
    awk -v seed="$((1651169767+run))" '
        NF && $1 !~ /^#/ {v[$1]=$2; w[$1]=$3}
        END {exit !(v["size"]==120 && w["size"]==120 && v["beta"]==0.7 && v["theta"]==0 &&
            v["num_live_pts"]==50 && v["num_single_site_stoc_upd"]==172800 && v["rng_seed"]==seed &&
            v["num_MC_step"]==20 && v["meas_every"]==8 && v["num_ns_meas"]==100001 &&
            v["start"]==1 && v["rng_start"]==0)}' "$leaf/input.conf" || fail "Unexpected stage-1 config: $leaf"
done
for id in "${old_ids[@]}"; do check_completed "$id"; done
[[ -f "$scratch/$mc_group/job_$mc_id/completed" ]] || fail "Incomplete MCMC reference: $mc_id"
for id in "${original_branches[@]}"; do
    case ${states[$id]:-} in
        COMPLETED) check_completed "$id" ;;
        PENDING|RUNNING|CONFIGURING|COMPLETING|SUSPENDED) ;;
        *) fail "Original batch 1–3 stage $id is neither complete nor active." ;;
    esac
done
echo 'Preflight passed. Batch 4 will resume from job 24881418 with seeds 1651169767–1651169770.'
[[ $mode == --submit ]] || exit 0
for command in sbatch scancel; do command -v "$command" >/dev/null || fail "Missing $command; run on UBELIX."; done

mkdir "$recovery"
printf '%s\n' "$accounting" > "$recovery/accounting_before.txt"
printf 'role\tjob_id\tparent_job_id\tdependency\tdirectory\n' > "$recovery/jobs.tsv"
for name in ${!SBATCH_@}; do unset "$name"; done
submit_stage() {
    local stage=$1 from=$2 response id dependency=-
    local -a options=()
    if [[ $stage == 3 ]]; then dependency="afterok:$from"; options=("--dependency=$dependency"); fi
    response=$(env -u NS_STOC -u NS_INIT_SWEEPS -u NS_INIT_SPACING -u NS_SEED_BASE -u NS_EXECUTABLE \
        NS_SCRATCH="$scratch" sbatch --parsable --export=ALL --chdir="$repo" --ntasks=4 --cpus-per-task=1 \
        --time="$simulation_time" "${options[@]}" --job-name="N4L120_to72_b4_recovery_s$stage" \
        --output="$recovery/slurm_stage${stage}_%j.out" N4_volume_benchmark/run_ubelix.sh 120 100000 "$base/job_$from") ||
        fail "Stage $stage submission failed. Inspect $recovery/jobs.tsv before any retry."
    id=${response%%;*}; [[ $id =~ ^[0-9]+$ ]] || fail "Unexpected sbatch response: $response"
    printf 'stage%s\t%s\t%s\t%s\t%s\n' "$stage" "$id" "$from" "$dependency" "$base/job_$id" >> "$recovery/jobs.tsv"
    echo "$id"
}
stage2=$(submit_stage 2 24881418)
stage3=$(submit_stage 3 "$stage2")
pending=()
for id in "${original_leaves[@]}"; do
    if [[ -f "$base/job_$id/completed" ]]; then check_completed "$id"; else pending+=("$id"); fi
done
pending+=("$stage3")
dependency="afterok:$(IFS=:; echo "${pending[*]}")"
response=$(NS_SCRATCH="$scratch" sbatch --parsable --export=ALL --chdir="$repo" --ntasks=1 --cpus-per-task=1 \
    --mem-per-cpu="$analysis_mem" --time="$analysis_time" "--dependency=$dependency" --output="$recovery/slurm_analysis_%j.out" \
    N4_volume_benchmark/analyze_N4_stream_expansion_ubelix.sh --to72 120 "${original_leaves[@]}" "$stage3") ||
    fail "Analysis submission failed. Both recovery stages are recorded in $recovery/jobs.tsv."
analysis=${response%%;*}; [[ $analysis =~ ^[0-9]+$ ]] || fail "Unexpected sbatch response: $response"
printf 'analysis\t%s\t-\t%s\t%s\n' "$analysis" "$dependency" "$repo/N4_L120_res/streams72_p172800_analysis_$analysis" >> "$recovery/jobs.tsv"
echo "Replacement stage 2: $stage2; stage 3: $stage3; analysis: $analysis"
echo "Recovery records: $recovery/jobs.tsv"
for id in 24881421 24881420; do
    if [[ ${states[$id]} == PENDING ]]; then
        scancel --state=PENDING "$id" || fail "Replacement jobs are recorded; could not cancel obsolete pending job $id."
    fi
done
