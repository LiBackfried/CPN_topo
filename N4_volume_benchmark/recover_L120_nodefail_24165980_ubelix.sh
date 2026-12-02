#!/bin/bash
# Repeat only the failed final 100k stage from its completed 200k parent.
set -euo pipefail
export LC_ALL=C
fail() { echo "$*" >&2; exit 1; }
[[ $# == 0 ]] || fail "Usage: bash $0"
repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)
cd "$repo"
[[ -r N4_volume_benchmark/retry_L120_recovery_analysis_ubelix.sh ]] || fail 'Sync the analysis retry helper first.'
scratch=${NS_SCRATCH:-/scratch/network/users/lb25v444/out_data}
[[ $scratch == /* ]] || fail 'NS_SCRATCH must be absolute.'
campaign="$repo/N4_volume_benchmark/stream_expansion.tNmGFo"
[[ -s "$campaign/jobs.tsv" ]] || fail "Missing campaign: $campaign"
recovery="$campaign/L120_nodefail_24165980_recovery"
[[ ! -e $recovery ]] || fail "Recovery already attempted; inspect $recovery/jobs.tsv before any retry."
for command in sacct sbatch scancel; do command -v "$command" >/dev/null || fail "Run on UBELIX: missing $command"; done
declare -A states=()
accounting=$(sacct -X -n -P -j 24165978,24165979,24165980,24165981,24165983,24165984,24165985 --format=JobIDRaw,State)
while IFS='|' read -r id state rest; do
    [[ -n $id ]] || continue
    states[$id]=${state%% *}
done <<< "$accounting"
[[ ${states[24165980]:-} == NODE_FAIL ]] || fail 'Expected failed stage 24165980 to be NODE_FAIL.'
for id in 24165978 24165979 24165981 24165983 24165984; do
    [[ ${states[$id]:-} == COMPLETED ]] || fail "Expected completed prerequisite: $id"
done
[[ ${states[24165985]:-} == PENDING || ${states[24165985]:-} == CANCELLED ]] || fail 'Obsolete analysis must be pending or already cancelled.'
base="$scratch/ns_N4_beta0p7_volume_benchmark/L120"
for id in 24165978 24165979 24165984; do
    [[ -f "$base/job_$id/completed" && -f "$base/job_$id/tasks" && -f "$base/job_$id/lattice" &&
       $(<"$base/job_$id/tasks") == 4 && $(<"$base/job_$id/lattice") == 120 ]] || fail "Wrong completed batch: $id"
done
[[ ! -e "$base/job_24165980/completed" ]] || fail 'Failed stage unexpectedly has a completion marker; inspect it first.'
parent="$base/job_24165979"
declare -A visited=()
for run in 0 1 2 3; do
    leaf="$parent/run_$run"; path=$leaf; total=0; visited=()
    while :; do
        path=$(cd "$path" && pwd -P)
        [[ ! -v visited[$path] ]] || fail "Cyclic ancestry: $path"; visited[$path]=1
        for file in input.conf dati.dat topo.dat acceptance_rate.dat log.dat; do [[ -s "$path/$file" ]] || fail "Missing history: $path/$file"; done
        grep -Fxq 'Theory: 2d CP^{N-1} model with N = 4' "$path/log.dat" || fail "Expected N=4 log: $path"
        start=1; rng=0; if [[ -f "$path/parent_run" ]]; then start=2; rng=1; fi
        updates=$(awk -v seed="$((364179709+run))" -v start="$start" -v rng="$rng" '
            NF && $1 !~ /^#/ {v[$1]=$2; w[$1]=$3}
            END {if(!(v["size"]==120 && w["size"]==120 && v["beta"]==0.7 && v["theta"]==0 &&
              v["num_live_pts"]==50 && v["num_single_site_stoc_upd"]==172800 && v["rng_seed"]==seed &&
              v["num_MC_step"]==20 && v["meas_every"]==8 && v["num_micro"]==4 && v["num_norm"]==1 &&
              v["num_replica"]==1 && v["num_cool_step"]==50 && v["meas_cool_every"]==5 &&
              v["start"]==start && v["rng_start"]==rng && v["num_ns_meas"] ~ /^[1-9][0-9]*$/ && v["num_ns_meas"]>1)) exit 1;
              print v["num_ns_meas"]-1}' "$path/input.conf") || fail "Unexpected parent settings: $path"
        total=$((total+updates))
        [[ -f "$path/parent_run" ]] || break
        link=$(<"$path/parent_run"); [[ -n $link ]] || fail 'Empty parent link.'; path="$path/$link"
    done
    ((total==200000)) || fail "Expected 200000 completed updates: $leaf ($total)"
    checkpoint=(live_energy.dat rng_state.dat)
    for ((live=0;live<50;live++)); do checkpoint+=("conf.dat_live_$live"); done
    for file in "${checkpoint[@]}"; do [[ -s "$leaf/$file" ]] || fail "Missing checkpoint: $leaf/$file"; done
done
executable="$parent/cpn_ns_N4"
[[ -x $executable ]] || fail "Missing parent executable: $executable"
module load OpenSSL/1.1
info=$("$executable" 2>&1 || true)
grep -Fxq 'Compiled with N = 4' <<< "$info" || fail 'Expected compiled N=4.'
mkdir "$recovery"
printf '%s\n' "$accounting" > "$recovery/accounting_before.txt"
printf 'role\tjob_id\tdirectory\tdependency\tparent_job_id\tseed_base\tcumulative_updates\n' > "$recovery/jobs.tsv"
printf 'run\tseed\n' > "$recovery/inherited_seeds.tsv"
for run in 0 1 2 3; do printf '%s\t%s\n' "$run" "$((364179709+run))" >> "$recovery/inherited_seeds.tsv"; done
sha256sum "$executable" > "$recovery/executable_sha256.txt"
for name in ${!SBATCH_@}; do unset "$name"; done
echo "L120 recovery records: $recovery"
response=$(env -u NS_STOC -u NS_INIT_SWEEPS -u NS_INIT_SPACING -u NS_SEED_BASE -u NS_EXECUTABLE \
    NS_SCRATCH="$scratch" sbatch --parsable --export=ALL --chdir="$repo" --ntasks=4 --cpus-per-task=1 \
    --time=12:00:00 --job-name=N4L120_repeat_final100k --output="$recovery/slurm_replacement_%j.out" \
    N4_volume_benchmark/run_ubelix.sh 120 100000 "$parent") || fail "Submission failed; inspect $recovery before retrying."
replacement=${response%%;*}; [[ $replacement =~ ^[0-9]+$ ]] || fail "Unexpected sbatch response: $response"
printf 'replacement\t%s\t%s\t-\t24165979\t364179709\t300000\n' "$replacement" "$base/job_$replacement" >> "$recovery/jobs.tsv"
echo "Submitted replacement $replacement: four inherited streams, +100000 from completed 200000 to 300000 updates"
printf -v retry 'env NS_SCRATCH=%q bash %q' "$scratch" "$repo/N4_volume_benchmark/retry_L120_recovery_analysis_ubelix.sh"
printf '%s\n' "$retry" > "$recovery/retry_analysis.txt"
NS_SCRATCH="$scratch" bash N4_volume_benchmark/retry_L120_recovery_analysis_ubelix.sh ||
    fail "Replacement already submitted. Retry analysis only using $recovery/retry_analysis.txt"
if [[ ${states[24165985]} == PENDING ]]; then
    scancel --state=PENDING 24165985 || fail "New jobs recorded; cancellation of obsolete analysis failed. Inspect $recovery"
    printf 'Cancelled obsolete pending analysis 24165985.\n' > "$recovery/obsolete_analysis.txt"
fi
echo "Records, logs and analysis retry command: $recovery"
