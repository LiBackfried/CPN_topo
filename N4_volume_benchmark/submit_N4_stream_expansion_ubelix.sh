#!/bin/bash
# Add 12 L66, 12 L90 and 8 high-proposal L120 independent NS streams.
set -euo pipefail
export LC_ALL=C
fail() { echo "$*" >&2; exit 1; }
[[ $# == 0 ]] || fail "Usage: bash $0"
repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)
cd "$repo"
source N4_volume_benchmark/n4_stream_expansion_plan.sh
for file in run_ubelix.sh analyze_N4_stream_expansion_ubelix.sh analyze_stream_expansion.py; do
    [[ -r N4_volume_benchmark/$file ]] || fail "Missing $file"
done
command -v sbatch >/dev/null || fail 'Run this submission helper on UBELIX.'
scratch=${NS_SCRATCH:-/scratch/network/users/lb25v444/out_data}
[[ $scratch == /* ]] || fail 'NS_SCRATCH must be absolute.'
declare -A used=() executable_by_L=() base_by_batch=()
existing_rows=() excluded_rows=()
reserve() {
    local seed=$1 role=$2
    [[ $seed =~ ^[1-9][0-9]{0,9}$ ]] && ((seed<2147483399)) && [[ ! -v used[$seed] ]] || fail "Invalid/duplicate seed: $seed ($role)"
    used[$seed]=1; excluded_rows+=("$role"$'\t'"$seed")
}
check_ns() {
    local lattice=$1 stoc=$2 expected=$3 id=$4 role=$5 root path leaf cfg seed total start rng steps parent run
    local -A visited=()
    root="$scratch/ns_N4_beta0p7_volume_benchmark/L$lattice/job_$id"
    [[ -f "$root/completed" && $(<"$root/tasks") == 4 && $(<"$root/lattice") == "$lattice" ]] || fail "Wrong completed NS input: $root"
    for run in 0 1 2 3; do
        leaf="$root/run_$run"; path=$leaf; total=0; visited=()
        seed=$(awk '$1=="rng_seed" {print $2}' "$leaf/input.conf")
        reserve "$seed" "L$lattice/$id/run_$run"
        existing_rows+=("$lattice"$'\t'"$role"$'\t'"$id"$'\t'"$run"$'\t'"$seed"$'\t'"$leaf")
        while :; do
            path=$(cd "$path" && pwd -P)
            [[ ! -v visited[$path] ]] || fail "Cyclic ancestry: $path"; visited[$path]=1
            for file in input.conf dati.dat topo.dat acceptance_rate.dat log.dat; do [[ -s "$path/$file" ]] || fail "Missing $path/$file"; done
            grep -Fxq 'Theory: 2d CP^{N-1} model with N = 4' "$path/log.dat" || fail "Expected N=4 log: $path"
            if [[ -f "$path/parent_run" ]]; then start=2; rng=1; else start=1; rng=0; fi
            steps=$(awk -v l="$lattice" -v p="$stoc" -v seed="$seed" -v start="$start" -v rng="$rng" '
                NF && $1 !~ /^#/ {v[$1]=$2; w[$1]=$3}
                END {if(!(v["size"]==l && w["size"]==l && v["beta"]==0.7 && v["theta"]==0 &&
                    v["num_single_site_stoc_upd"]==p && v["num_live_pts"]==50 && v["num_MC_step"]==20 &&
                    v["meas_every"]==8 && v["rng_seed"]==seed && v["start"]==start && v["rng_start"]==rng &&
                    v["num_micro"]==4 && v["num_norm"]==1 && v["num_replica"]==1 &&
                    v["num_cool_step"]==50 && v["meas_cool_every"]==5 && v["num_ns_meas"] ~ /^[1-9][0-9]*$/ && v["num_ns_meas"]>1)) exit 1;
                    print v["num_ns_meas"]-1}' "$path/input.conf") || fail "Wrong NS config: $path"
            total=$((total+steps))
            [[ -f "$path/parent_run" ]] || break
            parent=$(<"$path/parent_run"); [[ -n $parent ]] || fail "Empty parent link: $path"; path="$path/$parent"
        done
        ((total==expected)) || fail "Wrong cumulative depth: $leaf ($total versus $expected)"
    done
}
module load OpenSSL/1.1
for lattice in 66 90 120; do
    n4_expansion_plan "$lattice"
    for id in "${old_ids[@]}"; do check_ns "$L" "$proposals" "$depth" "$id" old; done
    mc="$scratch/$mc_group/job_$mc_id"
    [[ -f "$mc/completed" ]] || fail "Incomplete MCMC reference: $mc"
    # Older MCMC launchers write no lattice/tasks markers. Configs and logs
    # below are authoritative; still reject inconsistent markers if present.
    if [[ -e "$mc/lattice" ]]; then
        [[ -f "$mc/lattice" && $(<"$mc/lattice") == "$L" ]] || fail "Wrong MCMC lattice marker: $mc"
    fi
    if [[ -e "$mc/tasks" ]]; then
        [[ -f "$mc/tasks" && $(<"$mc/tasks") == 3 ]] || fail "Wrong MCMC task marker: $mc"
    fi
    mc_runs=("$mc"/run_*)
    [[ ${#mc_runs[@]} == 3 ]] || fail "Expected three MCMC run directories: $mc"
    for run in 0 1 2; do
        cfg="$mc/run_$run/input.conf"
        awk -v l="$L" -v b="$reference_beta" 'NF && $1 !~ /^#/ {v[$1]=$2; w[$1]=$3}
            END {exit !(v["size"]==l && w["size"]==l && v["beta"]==b && v["theta"]==0 &&
              v["num_MC_step"]==1000000 && v["meas_every"]==10 && v["num_cool_step"]==50 && v["meas_cool_every"]==5)}' "$cfg" || fail "Wrong MCMC config: $cfg"
        for file in dati.dat topo.dat log.dat; do [[ -s "$mc/run_$run/$file" ]] || fail "Missing MC file: $file"; done
        grep -Fxq 'Theory: 2d CP^{N-1} model with N = 4' "$mc/run_$run/log.dat" || fail "Expected N=4 reference log: $mc"
        reserve "$(awk '$1=="rng_seed" {print $2}' "$cfg")" "MCMC/L$L/run_$run"
    done
    executable="$scratch/ns_N4_beta0p7_volume_benchmark/L$L/job_${old_ids[0]}/cpn_ns_N4"
    [[ -x $executable ]] || fail "Missing saved binary: $executable"
    info=$("$executable" 2>&1 || true); grep -Fxq 'Compiled with N = 4' <<< "$info" || fail "Wrong compiled N: $executable"
    executable_by_L[$L]=$executable
done
# Reserve the separate L120 lower-proposal cohort and source-pilot seeds too.
for id in 22885157 22904262 22904264 23350703 23350705 23350707; do check_ns 120 86400 300000 "$id" separate_baseline; done
for seed in 2126073774 2126073775 2126073776 2126073777; do reserve "$seed" source_pilot; done
for planned in "$repo"/N4_volume_benchmark/stream_expansion.*/planned_seeds.tsv "$repo"/N4_L120_res/proposals172800_add16.*/planned_seeds.tsv; do
    [[ -f $planned ]] || continue
    # Seed is always the last column in these planned-seed records.
    while read -r seed; do
        [[ $seed =~ ^[1-9][0-9]{0,9}$ ]] && ((seed<2147483399)) || fail "Invalid prior seed plan: $planned"
        if [[ ! -v used[$seed] ]]; then reserve "$seed" previous_plan; fi
    done < <(awk -F '\t' 'NR>1 {print $NF}' "$planned")
done
campaign=$(mktemp -d "$repo/N4_volume_benchmark/stream_expansion.XXXXXX")
printf 'L\trole\tjob_id\tdirectory\tdependency\tseed_base\tcumulative_updates\n' > "$campaign/jobs.tsv"
printf 'L\tcohort\tjob_id\trun\tseed\tdirectory\n%s\n' "$(printf '%s\n' "${existing_rows[@]}")" > "$campaign/existing_streams.tsv"
printf 'role\tseed\n%s\n' "$(printf '%s\n' "${excluded_rows[@]}")" > "$campaign/excluded_seeds.tsv"
printf 'L\tbatch\trun\tseed\n' > "$campaign/planned_seeds.tsv"
printf 'L\tproposals\told_streams\tfresh_streams\ttotal_streams\tupdates\treference_beta\n' > "$campaign/settings.tsv"
for lattice in 66 90 120; do
    n4_expansion_plan "$lattice"
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$L" "$proposals" "$old_count" "$fresh_count" "$total_count" "$depth" "$reference_beta" >> "$campaign/settings.tsv"
    sha256sum "${executable_by_L[$L]}" >> "$campaign/executable_sha256.txt"
    for ((batch=1;batch<=batches;batch++)); do
        while :; do
            word=$(od -An -N4 -tu4 /dev/urandom); candidate=$((word%2147483300+1)); collision=0
            for run in 0 1 2 3; do if [[ -v used[$((candidate+run))] ]]; then collision=1; fi; done
            ((collision)) || break
        done
        base_by_batch[$L/$batch]=$candidate
        for run in 0 1 2 3; do used[$((candidate+run))]=1; printf '%s\t%s\t%s\t%s\n' "$L" "$batch" "$run" "$((candidate+run))" >> "$campaign/planned_seeds.tsv"; done
    done
done
git rev-parse HEAD > "$campaign/git_revision.txt"
sha256sum N4_volume_benchmark/{submit_N4_stream_expansion_ubelix.sh,n4_stream_expansion_plan.sh,analyze_N4_stream_expansion_ubelix.sh,analyze_stream_expansion.py,run_ubelix.sh} > "$campaign/source_sha256.txt"
for name in ${!SBATCH_@}; do unset "$name"; done
echo "N4 stream-expansion campaign records: $campaign"
for lattice in 66 90 120; do
    n4_expansion_plan "$lattice"; leaves=()
    for ((batch=1;batch<=batches;batch++)); do
        base=${base_by_batch[$L/$batch]}; parent=; parent_id=; cumulative=0; stage=0
        for updates in "${segments[@]}"; do
            stage=$((stage+1)); cumulative=$((cumulative+updates)); dependency=()
            if [[ -n $parent ]]; then
                dependency=("--dependency=afterok:$parent_id")
                response=$(env -u NS_STOC -u NS_INIT_SWEEPS -u NS_INIT_SPACING -u NS_SEED_BASE -u NS_EXECUTABLE \
                    NS_SCRATCH="$scratch" sbatch --parsable --export=ALL --chdir="$repo" --ntasks=4 --cpus-per-task=1 \
                    --time="$simulation_time" "${dependency[@]}" --job-name="N4L${L}_add_b${batch}_s${stage}" \
                    --output="$campaign/slurm_L${L}_b${batch}_s${stage}_%j.out" N4_volume_benchmark/run_ubelix.sh "$L" "$updates" "$parent") || fail "Submission failed; inspect $campaign/jobs.tsv before retrying."
            else
                response=$(env NS_SCRATCH="$scratch" NS_EXECUTABLE="${executable_by_L[$L]}" NS_STOC="$proposals" \
                    NS_INIT_SWEEPS=20 NS_INIT_SPACING=8 NS_SEED_BASE="$base" sbatch --parsable --export=ALL --chdir="$repo" \
                    --ntasks=4 --cpus-per-task=1 --time="$simulation_time" --job-name="N4L${L}_add_b${batch}_s${stage}" \
                    --output="$campaign/slurm_L${L}_b${batch}_s${stage}_%j.out" N4_volume_benchmark/run_ubelix.sh "$L" "$updates") || fail "Submission failed; inspect $campaign/jobs.tsv before retrying."
            fi
            id=${response%%;*}; [[ $id =~ ^[0-9]+$ ]] || fail "Unexpected sbatch response: $response"
            parent="$scratch/ns_N4_beta0p7_volume_benchmark/L$L/job_$id"; parent_id=$id
            printf '%s\tfresh%s_stage%s\t%s\t%s\t%s\t%s\t%s\n' "$L" "$batch" "$stage" "$id" "$parent" "${dependency[*]:--}" "$base" "$cumulative" >> "$campaign/jobs.tsv"
            echo "Submitted L$L batch $batch stage $stage: $id, four streams, $cumulative cumulative updates, seed base $base"
        done
        leaves+=("$parent_id")
    done
    dependency=$(IFS=:; echo "${leaves[*]}")
    printf -v command 'env NS_SCRATCH=%q sbatch --chdir=%q --ntasks=1 --cpus-per-task=1 --mem-per-cpu=8G --time=%s --dependency=afterok:%s --output=%q N4_volume_benchmark/analyze_N4_stream_expansion_ubelix.sh %s' \
        "$scratch" "$repo" "$analysis_time" "$dependency" "$campaign/slurm_L${L}_analysis_%j.out" "$L"
    printf '%s %s\n' "$command" "${leaves[*]}" > "$campaign/retry_L${L}_analysis.txt"
    response=$(NS_SCRATCH="$scratch" sbatch --parsable --export=ALL --chdir="$repo" --ntasks=1 --cpus-per-task=1 --mem-per-cpu=8G --time="$analysis_time" --dependency="afterok:$dependency" \
        --output="$campaign/slurm_L${L}_analysis_%j.out" N4_volume_benchmark/analyze_N4_stream_expansion_ubelix.sh "$L" "${leaves[@]}") || fail "Analysis submission failed; use $campaign/retry_L${L}_analysis.txt"
    id=${response%%;*}; [[ $id =~ ^[0-9]+$ ]] || fail "Unexpected analysis response: $response"
    printf '%s\tanalysis\t%s\t%s\tafterok:%s\t-\t%s\n' "$L" "$id" "$repo/N4_L${L}_res/streams${total_count}_p${proposals}_analysis_$id" "$dependency" "$depth" >> "$campaign/jobs.tsv"
    echo "Queued L$L analysis $id after ${leaves[*]}; total $total_count streams, reference MCMC $mc_id"
done
echo "Records, seeds, logs and analysis retry commands: $campaign"
