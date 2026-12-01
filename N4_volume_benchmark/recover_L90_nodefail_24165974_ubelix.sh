#!/bin/bash
# Replace only failed batch 1; keep completed batches 2 and 3.
set -euo pipefail
export LC_ALL=C
fail() { echo "$*" >&2; exit 1; }
[[ $# == 0 ]] || fail "Usage: bash $0"
repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)
cd "$repo"
scratch=${NS_SCRATCH:-/scratch/network/users/lb25v444/out_data}
[[ $scratch == /* ]] || fail 'NS_SCRATCH must be absolute.'
for command in sbatch sacct scancel; do command -v "$command" >/dev/null || fail "Run on UBELIX: missing $command"; done
campaign="$repo/N4_volume_benchmark/stream_expansion.tNmGFo"
[[ -s "$campaign/jobs.tsv" ]] || fail "Missing original campaign records: $campaign"
recovery="$campaign/L90_nodefail_24165974_recovery"
[[ ! -e $recovery ]] || fail "Recovery already attempted; inspect $recovery/jobs.tsv before any retry."
declare -A states=()
accounting=$(sacct -X -n -P -j 24165974,24165975,24165976,24165977 --format=JobIDRaw,State)
while IFS='|' read -r id state rest; do
    [[ -n $id ]] || continue
    states[$id]=${state%% *}
done <<< "$accounting"
[[ ${states[24165974]:-} == NODE_FAIL ]] || fail 'Expected failed job 24165974 to be NODE_FAIL.'
for id in 24165975 24165976; do
    [[ ${states[$id]:-} == COMPLETED ]] || fail "Expected completed batch: $id"
    root="$scratch/ns_N4_beta0p7_volume_benchmark/L90/job_$id"
    [[ -f "$root/completed" && -f "$root/lattice" && -f "$root/tasks" &&
       $(<"$root/lattice") == 90 && $(<"$root/tasks") == 4 ]] || fail "Wrong completed batch: $root"
done
[[ ${states[24165977]:-} == PENDING || ${states[24165977]:-} == CANCELLED ]] || fail 'Old analysis must be pending or already cancelled.'
failed="$scratch/ns_N4_beta0p7_volume_benchmark/L90/job_24165974"
[[ ! -e "$failed/completed" ]] || fail 'Failed batch unexpectedly has a completion marker; inspect it first.'
for run in 0 1 2 3; do
    awk -v seed="$((955605182+run))" 'NF && $1 !~ /^#/ {v[$1]=$2; w[$1]=$3}
        END {exit !(v["size"]==90 && w["size"]==90 && v["beta"]==0.7 && v["theta"]==0 &&
          v["num_live_pts"]==50 && v["num_single_site_stoc_upd"]==48600 && v["num_ns_meas"]==210001 &&
          v["num_MC_step"]==20 && v["meas_every"]==8 && v["rng_seed"]==seed && v["start"]==1 && v["rng_start"]==0)}' \
        "$failed/run_$run/input.conf" || fail "Unexpected failed-batch config: run_$run"
done
executable="$scratch/ns_N4_beta0p7_volume_benchmark/L90/job_22810844/cpn_ns_N4"
[[ -x $executable ]] || fail "Missing original N4 executable: $executable"
module load OpenSSL/1.1
info=$("$executable" 2>&1 || true)
grep -Fxq 'Compiled with N = 4' <<< "$info" || fail 'Expected compiled N=4.'
[[ -f "$failed/cpn_ns_N4" ]] && cmp -s "$executable" "$failed/cpn_ns_N4" || fail 'Original and failed-batch executable differ or are missing.'
mkdir "$recovery"
printf '%s\n' "$accounting" > "$recovery/accounting_before.txt"
printf 'role\tjob_id\tdirectory\tdependency\tseed_base\tcumulative_updates\n' > "$recovery/jobs.tsv"
printf 'run\tseed\n' > "$recovery/replacement_seeds.tsv"
for run in 0 1 2 3; do printf '%s\t%s\n' "$run" "$((955605182+run))" >> "$recovery/replacement_seeds.tsv"; done
sha256sum "$executable" > "$recovery/executable_sha256.txt"
for name in ${!SBATCH_@}; do unset "$name"; done
echo "L90 recovery records: $recovery"
response=$(env NS_SCRATCH="$scratch" NS_EXECUTABLE="$executable" NS_STOC=48600 \
    NS_INIT_SWEEPS=20 NS_INIT_SPACING=8 NS_SEED_BASE=955605182 sbatch --parsable --export=ALL \
    --chdir="$repo" --ntasks=4 --cpus-per-task=1 --time=12:00:00 --job-name=N4L90_replace_24165974 \
    --output="$recovery/slurm_replacement_%j.out" N4_volume_benchmark/run_ubelix.sh 90 210000) || fail "Submission failed; inspect $recovery before retrying."
replacement=${response%%;*}; [[ $replacement =~ ^[0-9]+$ ]] || fail "Unexpected sbatch response: $response"
printf 'replacement\t%s\t%s\t-\t955605182\t210000\n' "$replacement" \
    "$scratch/ns_N4_beta0p7_volume_benchmark/L90/job_$replacement" >> "$recovery/jobs.tsv"
dependency="afterok:$replacement:24165975:24165976"
printf -v retry 'env NS_SCRATCH=%q sbatch --chdir=%q --ntasks=1 --cpus-per-task=1 --mem-per-cpu=8G --time=08:00:00 --dependency=%s --output=%q N4_volume_benchmark/analyze_N4_stream_expansion_ubelix.sh 90 %s 24165975 24165976' \
    "$scratch" "$repo" "$dependency" "$recovery/slurm_analysis_%j.out" "$replacement"
printf '%s\n' "$retry" > "$recovery/retry_analysis.txt"
response=$(NS_SCRATCH="$scratch" sbatch --parsable --export=ALL --chdir="$repo" --ntasks=1 --cpus-per-task=1 \
    --mem-per-cpu=8G --time=08:00:00 --dependency="$dependency" --output="$recovery/slurm_analysis_%j.out" \
    N4_volume_benchmark/analyze_N4_stream_expansion_ubelix.sh 90 "$replacement" 24165975 24165976) || \
    fail "Replacement already submitted. Retry analysis only using $recovery/retry_analysis.txt"
analysis=${response%%;*}; [[ $analysis =~ ^[0-9]+$ ]] || fail "Unexpected sbatch response: $response"
printf 'analysis\t%s\t%s\t%s\t-\t210000\n' "$analysis" \
    "$repo/N4_L90_res/streams24_p48600_analysis_$analysis" "$dependency" >> "$recovery/jobs.tsv"
# Cancel only the obsolete pending analysis, after its replacement is recorded.
if [[ ${states[24165977]} == PENDING ]]; then
    scancel --state=PENDING 24165977 || fail "New jobs recorded in $recovery; cancellation of obsolete analysis failed."
    printf 'Cancelled obsolete pending analysis 24165977.\n' > "$recovery/obsolete_analysis.txt"
fi
echo "Submitted replacement $replacement: four streams, 210000 updates, original seed base 955605182"
echo "Queued analysis $analysis after $replacement 24165975 24165976; total 24 streams, MCMC 22635137"
echo "Records, logs and analysis retry command: $recovery"
