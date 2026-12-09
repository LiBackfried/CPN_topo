#!/bin/bash
# Submit one L=150 stage and its dependent depth analysis from the login node.
set -euo pipefail
export LC_ALL=C
fail() { echo "$*" >&2; exit 1; }
repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)
setup="$repo/N21_L150_ubelix_benchmark"
scratch=${NS_SCRATCH:-/scratch/network/users/lb25v444/out_data}
[[ $scratch == /* ]] || fail 'NS_SCRATCH must be absolute.'
command -v sbatch >/dev/null || fail 'Run this driver on the UBELIX login node.'
mode=${1:-pilot}
parent=0
case $mode in
    pilot)
        [[ $# -le 1 ]] || fail 'Usage: submit_ubelix.sh pilot'
        total=500
        wall=${NS_WALLTIME:-1-16:00:00}
        executable="$repo/cpn_ns_L150_N21"
        [[ -x $executable ]] || fail 'Run build_N21_ubelix.sh l150 first.'
        module purge
        module load OpenSSL/1.1
        info=$("$executable" 2>&1 || true)
        grep -Fxq 'Compiled with N = 21' <<< "$info" || fail 'Expected an N=21 executable.'
        grep -aFq '#Heatbath init wall time:' "$executable" || fail 'Expected the L150 pilot build.'
        mkdir -p "$scratch"
        campaign=$(mktemp -d "$scratch/ns_N21_L150_b060.XXXXXXXX")
        snapshot="$campaign/snapshot"
        mkdir -p "$snapshot"/{utils,N4_volume_benchmark,N21_L72_ubelix_benchmark}
        cp "$setup/"{stage_ubelix.sh,analyze_stage.py} "$snapshot/"
        cp "$repo/N21_L72_ubelix_benchmark/input.template" "$snapshot/"
        cp "$repo/N21_L72_ubelix_benchmark/summarize.py" "$snapshot/N21_L72_ubelix_benchmark/"
        cp "$repo/analyze_nested_sampling.py" "$snapshot/"
        cp "$repo/utils/"{cpn_io.py,nest_sampl.py} "$snapshot/utils/"
        cp "$repo/N4_volume_benchmark/scan_depth.py" "$snapshot/N4_volume_benchmark/"
        cp "$executable" "$snapshot/"
        if [[ -r $executable.build_info.txt ]]; then cp "$executable.build_info.txt" "$snapshot/"; fi
        (cd "$snapshot"; sha256sum cpn_ns_L150_N21 ./*.sh ./*.py input.template utils/*.py \
            N4_volume_benchmark/*.py N21_L72_ubelix_benchmark/*.py > sources.sha256)
        ;;
    continue|analyze)
        if [[ $mode == continue ]]; then
            [[ $# == 4 ]] || fail 'Usage: submit_ubelix.sh continue CAMPAIGN PARENT_JOB TOTAL_UPDATES'
        else
            [[ $# == 3 ]] || fail 'Usage: submit_ubelix.sh analyze CAMPAIGN SIMULATION_JOB'
        fi
        campaign=$(cd "$2" && pwd -P)
        snapshot="$campaign/snapshot"
        [[ $3 =~ ^[1-9][0-9]*$ ]] || fail 'Expected a numeric simulation job ID.'
        [[ -f $campaign/job_$3/completed ]] || fail "Simulation $3 has no completed marker."
        (cd "$snapshot"; sha256sum -c --status sources.sha256) || fail 'Campaign snapshot check failed.'
        if [[ $mode == continue ]]; then
            parent=$3 total=$4
            previous=$(<"$campaign/job_$parent/total_updates.txt")
            [[ $total =~ ^[1-9][0-9]{0,6}$ && $previous =~ ^[1-9][0-9]{0,6}$ ]] &&
                (( total > previous )) || fail 'Total updates must exceed the parent depth.'
            wall=${NS_WALLTIME:-12:00:00}
        else
            simulation=$3
        fi
        ;;
    *) fail 'Use pilot, continue, or analyze.' ;;
esac

mkdir -p "$repo/N21_benchmark_results"
cd "$repo"
for name in ${!SBATCH_@}; do unset "$name"; done
echo "Campaign: $campaign"
submit() {
    local id
    id=$(sbatch --parsable --export=ALL --chdir="$campaign" --cpus-per-task=1 \
        --output="$campaign/slurm_%j.out" --error="$campaign/slurm_%j.err" "$@") || return 1
    id=${id%%;*}
    [[ $id =~ ^[1-9][0-9]*$ ]] || return 1
    printf '%s\n' "$id"
}
dependency=()
if [[ $mode != analyze ]]; then
    simulation=$(submit --ntasks=4 --mem-per-cpu=2G --time="$wall" --job-name="N21_L150_$total" \
        "$snapshot/stage_ubelix.sh" run "$campaign" "$parent" "$total") ||
        fail "Simulation submission failed in $campaign."
    printf '%s\t%s\n' "$parent" "$total" > "$campaign/submission_$simulation.tsv"
    echo "Simulation $simulation. Target depth: $total updates per stream."
    dependency=(--dependency="afterok:$simulation")
fi
analysis=$(submit --ntasks=1 --mem-per-cpu=8G --time=02:00:00 --job-name=N21_L150_depth \
    "${dependency[@]}" "$snapshot/stage_ubelix.sh" analyze "$campaign" "$simulation") ||
    fail "Analysis submission failed. Retry with analyze $campaign $simulation."
echo "Analysis $analysis. Worktree results: $repo/N21_benchmark_results/L150_stage_$analysis"
printf 'sacct -j %s,%s --format=JobID,JobName,State,ExitCode,Elapsed,AllocCPUS,MaxRSS\n' "$simulation" "$analysis"
