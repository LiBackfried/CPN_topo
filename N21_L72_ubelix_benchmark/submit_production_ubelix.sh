#!/bin/bash
# Submit the 24-stream production cohort or add eight streams to it.
set -euo pipefail
export LC_ALL=C
fail() { echo "$*" >&2; exit 1; }
[[ $# == 0 || ( ${1:-} == expand && $# -le 2 ) ]] ||
    fail "Usage: bash $0 [expand [ORIGINAL_SCRATCH_CAMPAIGN]]"
repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)
setup="$repo/N21_L72_ubelix_benchmark"
scratch=${NS_SCRATCH:-/scratch/network/users/lb25v444/out_data}
executable=${NS_EXECUTABLE:-$repo/cpn_ns_N21}
baseline=
batch_count=6
run_setup="$setup"
if [[ ${1:-} == expand ]]; then
    baseline=$(cd "${2:-$scratch/ns_N21_L72_production.FxkyaWbN}" && pwd -P) ||
        fail 'The original 24-stream scratch campaign is required.'
    run_setup="$baseline/snapshot"
    executable="$run_setup/cpn_ns_N21"
    batch_count=2
    (cd "$run_setup"; sha256sum -c --status scripts.sha256) ||
        fail 'The original production scripts or input template failed their checksum.'
    sha256sum -c --status "$run_setup/executable.sha256" ||
        fail 'The original production executable failed its checksum.'
    awk -F '\t' '
        NR==1 {if ($0!="proposals\tupdates\tseed_base\tjob_id\tjob_directory") bad=1; next}
        NF!=5 || $1!=31000 || $2!=5000 || $4 !~ /^[1-9][0-9]*$/ ||
            $3!=300000000+4*$4 || seen[$4]++ {bad=1}
        END {exit (bad || NR!=7)}
    ' "$baseline/jobs.tsv" || fail 'Expected six original four-stream production jobs.'
    while IFS=$'\t' read -r proposals updates seed job path; do
        [[ $proposals == proposals ]] && continue
        [[ $path -ef "$baseline/job_$job" && -f $path/completed ]] ||
            fail "Missing completed production job: $path"
        for index in {0..3}; do
            run="$path/run_$index"
            [[ -f $run/completed ]] || fail "Incomplete production stream: $run"
            for file in input.conf dati.dat topo.dat acceptance_rate.dat live_energy.dat log.dat timing.txt node.txt stdout.log; do
                [[ -s $run/$file ]] || fail "Missing production analysis input: $run/$file"
            done
        done
    done < "$baseline/jobs.tsv"
fi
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
cp "$run_setup/"{run_ubelix.sh,input.template} "$snapshot/"
cp "$setup/"{analyze_production_ubelix.sh,summarize.py} "$snapshot/"
cp "$repo/analyze_nested_sampling.py" "$snapshot/"
cp "$repo/utils/"*.py "$snapshot/utils/"
cp "$repo/N4_volume_benchmark/"{scan_depth.py,plot_L120_charge_evolution.py,export_charge_moments.py} \
    "$snapshot/N4_volume_benchmark/"
cp "$executable" "$snapshot/cpn_ns_N21"
if [[ -r $executable.build_info.txt ]]; then cp "$executable.build_info.txt" "$snapshot/build_info.txt"; fi
if [[ -n $baseline ]]; then
    printf '%s\n' "$baseline" > "$campaign/baseline_campaign.txt"
    cp "$baseline/jobs.tsv" "$campaign/baseline_jobs.tsv"
    if [[ -r $run_setup/build_info.txt ]]; then cp "$run_setup/build_info.txt" "$snapshot/build_info.txt"; fi
fi
sha256sum "$snapshot/cpn_ns_N21" > "$snapshot/executable.sha256"
(cd "$snapshot"; sha256sum ./*.sh ./*.py input.template utils/*.py N4_volume_benchmark/*.py > scripts.sha256)

manifest="$campaign/jobs.tsv"
printf 'proposals\tupdates\tseed_base\tjob_id\tjob_directory\n' > "$manifest"
for name in ${!SBATCH_@}; do unset "$name"; done
cd "$repo"
echo "Campaign: $campaign"
if [[ -n $baseline ]]; then echo "Original 24-stream campaign: $baseline"; fi
jobs=()
for ((batch=1; batch<=batch_count; batch++)); do
    job=$(sbatch --parsable --export=ALL --chdir="$campaign" --ntasks=4 --cpus-per-task=1 \
        --mem-per-cpu=2G --time=06:00:00 --job-name="N21_L72_NS_$batch" \
        --output="$campaign/slurm_%j.out" --error="$campaign/slurm_%j.err" \
        "$snapshot/run_ubelix.sh" 31000 5000 auto "$campaign" long-prior) ||
        fail "Simulation submission failed. See $manifest for jobs already submitted."
    job=${job%%;*}
    [[ $job =~ ^[1-9][0-9]*$ ]] || fail "Unexpected sbatch response: $job"
    jobs+=("$job")
    printf '31000\t5000\t%s\t%s\t%s\n' "$((300000000 + 4*job))" "$job" "$campaign/job_$job" >> "$manifest"
    echo "Submitted $job for batch $batch of $batch_count, four streams."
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
