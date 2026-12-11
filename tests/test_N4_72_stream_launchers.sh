#!/bin/bash
# Extend the existing simulation and Slurm mocks with the completed 56-stream leaves.
set -euo pipefail
fixture_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)
source "$fixture_dir/test_N4_56_stream_launchers.sh"
for file in submit_N4_56to72_ubelix.sh retry_N4_streams72_analysis_ubelix.sh; do
    cp "$repo/N4_volume_benchmark/$file" "$project/N4_volume_benchmark/"
    bash -n "$project/N4_volume_benchmark/$file"
done
for lattice in 66 90 120; do
    case $lattice in
        66) first_mock=30000001; first_real=24732552; count=3 ;;
        90) first_mock=30000005; first_real=24732556; count=3 ;;
        120) first_mock=30000009; first_real=24732560; count=9 ;;
    esac
    root="$scratch/ns_N4_beta0p7_volume_benchmark/L$lattice"
    for ((i=0; i<count; i++)); do
        id=$((first_real+i))
        cp -a "$root/job_$((first_mock+i))" "$root/job_$id"
        if ((lattice==120 && i%3!=0)); then
            for run in 0 1 2 3; do printf '../../job_%s/run_%s\n' "$((id-1))" "$run" > "$root/job_$id/run_$run/parent_run"; done
        fi
    done
done
sed -i 's/3000000/3100000/g' "$work/bin/sbatch" "$work/bin/sacct"
: > "$MOCK_RECORD"; : > "$MOCK_ANALYSIS"; echo 0 > "$MOCK_RANDOM_COUNT"
submit=N4_volume_benchmark/submit_N4_56to72_ubelix.sh
retry=N4_volume_benchmark/retry_N4_streams72_analysis_ubelix.sh
bash "$submit" > "$work/to72_submit.log"
campaign=$(awk -F ': ' '/^N4 72-stream campaign records:/ {print $2}' "$work/to72_submit.log")
[[ $(wc -l < "$MOCK_RECORD") == 23 && $(wc -l < "$campaign/jobs.tsv") == 24 ]]
[[ $(wc -l < "$campaign/existing_streams.tsv") == 169 && $(wc -l < "$campaign/planned_seeds.tsv") == 49 ]]
awk -F '\t' 'NR==FNR {if(FNR>1) used[$2]=1; next} FNR>1 {if($4<=0 || $4>=2147483399 || used[$4]++) exit 1; count[$1]++}
    END {if(count[66]!=16 || count[90]!=16 || count[120]!=16) exit 1}' "$campaign/excluded_seeds.tsv" "$campaign/planned_seeds.tsv"
grep -q -- '--mem-per-cpu=12G.*--dependency=afterok:31000001:31000002:31000003:31000004 .*--to72 66 ' "$MOCK_RECORD"
grep -q -- '--mem-per-cpu=12G.*--dependency=afterok:31000006:31000007:31000008:31000009 .*--to72 90 ' "$MOCK_RECORD"
grep -q -- '--mem-per-cpu=16G.*--dependency=afterok:31000013:31000016:31000019:31000022 .*--to72 120 ' "$MOCK_RECORD"
if bash "$retry" 66 "$campaign" > "$work/to72_duplicate.log" 2>&1; then exit 1; fi
[[ $(wc -l < "$MOCK_RECORD") == 23 ]]

# The new fourth batch's failed middle stage must stop re-submission of analysis.
cp "$campaign/jobs.tsv" "$work/to72_all_jobs.saved"
awk -F '\t' '!($1==120 && $2=="analysis")' "$work/to72_all_jobs.saved" > "$campaign/jobs.tsv"
if MOCK_BAD_STAGE_ID=31000021 bash "$retry" 120 "$campaign" > "$work/to72_ancestor.log" 2>&1; then exit 1; fi
grep -q 'Simulation stage 31000021' "$work/to72_ancestor.log"
[[ $(wc -l < "$MOCK_RECORD") == 23 ]]
cp "$work/to72_all_jobs.saved" "$campaign/jobs.tsv"

for lattice in 66 90 120; do
    n4_72_stream_plan "$lattice"
    [[ $old_count == 56 && $fresh_count == 16 && $total_count == 72 && ${#old_ids[@]} == 14 ]]
    root="$scratch/ns_N4_beta0p7_volume_benchmark/L$lattice"
    leaves=()
    for batch in 1 2 3 4; do
        seed=$(awk -F '\t' -v l="$lattice" -v b="$batch" '$1==l && $2==b && $3==0 {print $4}' "$campaign/planned_seeds.tsv")
        parent=; stage=0
        for updates in "${segments[@]}"; do
            stage=$((stage+1))
            id=$(awk -F '\t' -v l="$lattice" -v role="fresh${batch}_stage$stage" '$1==l && $2==role {print $3}' "$campaign/jobs.tsv")
            if [[ -z $parent ]]; then
                SLURM_NTASKS=4 SLURM_JOB_ID=$id NS_STOC="$proposals" NS_SEED_BASE="$seed" NS_INIT_SWEEPS=20 NS_INIT_SPACING=8 \
                    NS_EXECUTABLE="$root/job_${old_ids[0]}/cpn_ns_N4" bash N4_volume_benchmark/run_ubelix.sh "$lattice" "$updates" > "$work/job_$id.log"
            else
                before=$(sha256sum "$parent/run_0/rng_state.dat")
                SLURM_NTASKS=4 SLURM_JOB_ID=$id bash N4_volume_benchmark/run_ubelix.sh "$lattice" "$updates" "$parent" > "$work/job_$id.log"
                [[ $(sha256sum "$parent/run_0/rng_state.dat") == "$before" ]]
            fi
            parent="$root/job_$id"
            [[ -f "$parent/completed" ]]
            for run in 0 1 2 3; do
                grep -Fxq "rng_seed $((seed+run))" "$parent/run_$run/input.conf"
                grep -Fxq "num_ns_meas $((updates+1))" "$parent/run_$run/input.conf"
            done
        done
        leaves+=("$id")
    done
    analysis_id=$(awk -F '\t' -v l="$lattice" '$1==l && $2=="analysis" {print $3}' "$campaign/jobs.tsv")
    SLURM_NTASKS=1 SLURM_JOB_ID=$analysis_id bash N4_volume_benchmark/analyze_N4_stream_expansion_ubelix.sh --to72 "$lattice" "${leaves[@]}" > "$work/to72_L${lattice}_analysis.log"
    [[ -f "$project/N4_L${lattice}_res/streams72_p${proposals}_analysis_$analysis_id/completed" ]]
done
[[ $(grep -c -- '--expected-old 56 --expected-fresh 16' "$MOCK_ANALYSIS") == 3 ]]
[[ $(grep -c -- '--subset-counts 8 16 24 32 44 56 --seed 20261211' "$MOCK_ANALYSIS") == 3 ]]
echo "Passed: 48 fresh seeds, 20 simulation jobs, three analyses and fourth-batch dependency guards. Artifacts: $work"
