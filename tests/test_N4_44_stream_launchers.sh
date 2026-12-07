#!/bin/bash
# Full local fixtures: no real Slurm submissions or physics production runs.
set -euo pipefail
fixture_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)
source "$fixture_dir/test_L66_L90_32_stream_launchers.sh"
for file in submit_N4_32to44_ubelix.sh retry_N4_streams44_analysis_ubelix.sh; do
    cp "$repo/N4_volume_benchmark/$file" "$project/N4_volume_benchmark/"
    bash -n "$project/N4_volume_benchmark/$file"
done
for spec in '66 26000001 24393417' '66 26000002 24393418' '90 26000004 24393420' '90 26000005 24393421' \
    '120 99009 24165978' '120 99010 24165979' '120 99011 24229114' \
    '120 99012 24165981' '120 99013 24165983' '120 99014 24165984'; do
    read -r lattice from to <<< "$spec"
    cp -a "$scratch/ns_N4_beta0p7_volume_benchmark/L$lattice/job_$from" "$scratch/ns_N4_beta0p7_volume_benchmark/L$lattice/job_$to"
done
# Give the two recovered L120 histories the actual parent job IDs.
for spec in '24165979 24165978' '24229114 24165979' '24165983 24165981' '24165984 24165983'; do
    read -r leaf parent_id <<< "$spec"
    for run in 0 1 2 3; do echo "../../job_$parent_id/run_$run" > "$scratch/ns_N4_beta0p7_volume_benchmark/L120/job_$leaf/run_$run/parent_run"; done
done
cat > "$work/bin/sacct" <<'SH'
#!/bin/bash
for n in {1..100}; do
    id=$((28000000+n)); state=RUNNING
    if [[ ${MOCK_BAD_STAGE_ID:-} == "$id" ]]; then state=NODE_FAIL; fi
    printf '%s|%s|\n' "$id" "$state"
done
SH
cat > "$work/bin/sbatch" <<'SH'
#!/bin/bash
set -euo pipefail
[[ ! -v SBATCH_NTASKS && ! -v SBATCH_TIMELIMIT ]]
for arg in "$@"; do
    case $arg in --dependency=*225*|--dependency=*228*|--dependency=*241*|--dependency=*242*|--dependency=*243*) exit 1 ;; esac
done
if [[ -n ${MOCK_FAIL_MATCH:-} && $* == *"$MOCK_FAIL_MATCH"* ]]; then exit 1; fi
id=$((28000001+$(wc -l < "$MOCK_RECORD")))
printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$id" "${NS_STOC:-}" "${NS_INIT_SWEEPS:-}" "${NS_INIT_SPACING:-}" "${NS_SEED_BASE:-}" "${NS_EXECUTABLE:-}" "$*" >> "$MOCK_RECORD"
echo "$id;mockcluster"
SH
cat > "$work/bin/od" <<'SH'
#!/bin/bash
n=$(cat "$MOCK_RANDOM_COUNT"); echo "$((n+1))" > "$MOCK_RANDOM_COUNT"
words=(66000999 2010000000 1800000000 1800000000 1810000000 1820000000 1830000000 1840000000 1850000000 1860000000 1870000000 1880000000)
if ((n<12)); then echo "${words[$n]}"; else echo "$((1890000000+n*100))"; fi
SH
chmod +x "$work/bin/"{sacct,sbatch,od}
: > "$MOCK_RECORD"; : > "$MOCK_ANALYSIS"; echo 0 > "$MOCK_RANDOM_COUNT"
cfg="$scratch/ns_N4_beta0p7_volume_benchmark/L120/job_24229114/run_0/input.conf"
cp "$cfg" "$work/to44_old120.saved"; sed -i 's/num_ns_meas 100001/num_ns_meas 100000/' "$cfg"
if bash N4_volume_benchmark/submit_N4_32to44_ubelix.sh > "$work/to44_bad_depth.log" 2>&1; then exit 1; fi
cp "$work/to44_old120.saved" "$cfg"; [[ ! -s $MOCK_RECORD ]]
SBATCH_NTASKS=1 SBATCH_TIMELIMIT=1 NS_STOC=1 NS_EXECUTABLE=/missing \
    bash N4_volume_benchmark/submit_N4_32to44_ubelix.sh > "$work/to44_submit.log"
campaign=$(awk -F ': ' '/^N4 44-stream campaign records:/ {print $2}' "$work/to44_submit.log")
[[ $(wc -l < "$MOCK_RECORD") == 18 && $(wc -l < "$campaign/jobs.tsv") == 19 ]]
[[ $(wc -l < "$campaign/existing_streams.tsv") == 97 && $(wc -l < "$campaign/planned_seeds.tsv") == 37 ]]
awk -F '\t' 'NR==FNR {if(FNR>1) used[$2]=1; next} FNR>1 {if($4<=0 || $4>=2147483399 || used[$4]++) exit 1; count[$1]++}
    END {if(count[66]!=12 || count[90]!=12 || count[120]!=12) exit 1}' "$campaign/excluded_seeds.tsv" "$campaign/planned_seeds.tsv"
grep -q $'90\t24211897\t' "$campaign/existing_streams.tsv"
grep -q $'120\t24229114\t' "$campaign/existing_streams.tsv"
! grep -Eq '24165974|24165980' "$campaign/existing_streams.tsv"
grep -q -- '--dependency=afterok:28000001:28000002:28000003 .*--to44 66 28000001 28000002 28000003' "$MOCK_RECORD"
grep -q -- '--dependency=afterok:28000005:28000006:28000007 .*--to44 90 28000005 28000006 28000007' "$MOCK_RECORD"
grep -q -- '--dependency=afterok:28000011:28000014:28000017 .*--to44 120 28000011 28000014 28000017' "$MOCK_RECORD"
awk -F '\t' 'NR==10 || NR==11 || NR==13 || NR==14 || NR==16 || NR==17 {for(i=2;i<=6;i++) if($i!="") exit 1}' "$MOCK_RECORD"
# A failed intermediate stage must block a retry even when the leaf is pending.
cp "$campaign/jobs.tsv" "$work/to44_all_jobs.saved"
awk -F '\t' '!($1==120 && $2=="analysis")' "$campaign/jobs.tsv" > "$work/to44_no120analysis"
cp "$work/to44_no120analysis" "$campaign/jobs.tsv"
retry=N4_volume_benchmark/retry_N4_streams44_analysis_ubelix.sh
if MOCK_BAD_STAGE_ID=28000010 bash "$retry" 120 "$campaign" > "$work/to44_failed_ancestor.log" 2>&1; then exit 1; fi
grep -q 'Simulation stage 28000010' "$work/to44_failed_ancestor.log"
[[ $(wc -l < "$MOCK_RECORD") == 18 ]]
cp "$work/to44_all_jobs.saved" "$campaign/jobs.tsv"
export SLURM_NTASKS=4 SLURM_CPUS_PER_TASK=1
for lattice in 66 90 120; do
    n4_44_stream_plan "$lattice"
    [[ $old_count == 32 && $fresh_count == 12 && $total_count == 44 && ${#old_ids[@]} == 8 ]]
    before=$(sha256sum "$scratch/ns_N4_beta0p7_volume_benchmark/L$L/job_${old_ids[6]}/run_0/input.conf")
    for batch in 1 2 3; do
        base_seed=$(awk -F '\t' -v l="$L" -v b="$batch" '$1==l && $2==b && $3==0 {print $4}' "$campaign/planned_seeds.tsv")
        parent=; stage=0
        for updates in "${segments[@]}"; do
            stage=$((stage+1)); id=$(awk -F '\t' -v l="$L" -v role="fresh${batch}_stage$stage" '$1==l && $2==role {print $3}' "$campaign/jobs.tsv")
            root="$scratch/ns_N4_beta0p7_volume_benchmark/L$L/job_$id"
            if [[ -z $parent ]]; then
                NS_STOC="$proposals" NS_INIT_SWEEPS=20 NS_INIT_SPACING=8 NS_SEED_BASE="$base_seed" \
                    NS_EXECUTABLE="$scratch/ns_N4_beta0p7_volume_benchmark/L$L/job_${old_ids[0]}/cpn_ns_N4" \
                    SLURM_JOB_ID=$id bash N4_volume_benchmark/run_ubelix.sh "$L" "$updates" > "$work/to44_L${L}_b${batch}_s${stage}.log"
                start=1; rng=0
            else
                checkpoint_before=$(sha256sum "$parent/run_0/rng_state.dat")
                env -u NS_STOC -u NS_INIT_SWEEPS -u NS_INIT_SPACING -u NS_SEED_BASE -u NS_EXECUTABLE \
                    SLURM_JOB_ID=$id bash N4_volume_benchmark/run_ubelix.sh "$L" "$updates" "$parent" > "$work/to44_L${L}_b${batch}_s${stage}.log"
                [[ $(sha256sum "$parent/run_0/rng_state.dat") == "$checkpoint_before" ]]
                start=2; rng=1
            fi
            [[ -f "$root/completed" ]]
            for run in 0 1 2 3; do
                awk -v l="$L" -v p="$proposals" -v n="$((updates+1))" -v seed="$((base_seed+run))" -v start="$start" -v rng="$rng" '
                    {v[$1]=$2; w[$1]=$3} END {exit !(v["size"]==l && w["size"]==l && v["num_ns_meas"]==n &&
                    v["num_single_site_stoc_upd"]==p && v["rng_seed"]==seed && v["start"]==start && v["rng_start"]==rng &&
                    v["num_MC_step"]==20 && v["meas_every"]==8)}' "$root/run_$run/input.conf"
                if [[ -n $parent ]]; then [[ $(realpath "$root/run_$run/$(cat "$root/run_$run/parent_run")") == "$parent/run_$run" ]]; fi
            done
            parent=$root
        done
    done
    [[ $(sha256sum "$scratch/ns_N4_beta0p7_volume_benchmark/L$L/job_${old_ids[6]}/run_0/input.conf") == "$before" ]]
    analysis_id=$(awk -F '\t' -v l="$L" '$1==l && $2=="analysis" {print $3}' "$campaign/jobs.tsv")
    mapfile -t leaves < <(awk -F '\t' -v l="$L" -v d="$depth" '$1==l && $2~/^fresh/ && $7==d {print $3}' "$campaign/jobs.tsv")
    SLURM_NTASKS=1 SLURM_JOB_ID=$analysis_id bash N4_volume_benchmark/analyze_N4_stream_expansion_ubelix.sh --to44 "$L" "${leaves[@]}" > "$work/to44_L${L}_analysis.log"
    [[ -f "$project/N4_L${L}_res/streams44_p${proposals}_analysis_$analysis_id/completed" ]]
done
[[ $(grep -c -- '--expected-old 32 --expected-fresh 12' "$MOCK_ANALYSIS") == 3 ]]
[[ $(grep -c -- '--subset-counts 8 16 24 32 --seed 20261207' "$MOCK_ANALYSIS") == 3 ]]
grep -q -- '--lattice 120 --proposals 172800 --updates 300000' "$MOCK_ANALYSIS"
if bash "$retry" 66 "$campaign" > "$work/to44_duplicate.log" 2>&1; then exit 1; fi
cp "$work/to44_no120analysis" "$campaign/jobs.tsv"
bash "$retry" 120 "$campaign" > "$work/to44_completed_retry.log"
last=$(tail -n 1 "$MOCK_RECORD"); [[ $last != *--dependency=* && $last == *'--to44 120 28000011 28000014 28000017' ]]
# Accepted simulations survive a rejected analysis; mixed retries depend on active leaves only.
if MOCK_FAIL_MATCH='--to44 120' bash N4_volume_benchmark/submit_N4_32to44_ubelix.sh > "$work/to44_partial.log" 2>&1; then exit 1; fi
partial=$(awk -F ': ' '/^N4 44-stream campaign records:/ {print $2}' "$work/to44_partial.log")
[[ $(wc -l < "$partial/jobs.tsv") == 18 && -s "$partial/retry_L120_analysis.txt" ]]
mapfile -t complete_branch < <(awk -F '\t' '$1==120 && $2~/^fresh1_stage/ {print $3}' "$partial/jobs.tsv")
for id in "${complete_branch[@]}"; do
    root="$scratch/ns_N4_beta0p7_volume_benchmark/L120/job_$id"
    mkdir "$root"; touch "$root/completed"; echo 120 > "$root/lattice"; echo 4 > "$root/tasks"
done
bash "$partial/retry_L120_analysis.txt" > "$work/to44_mixed_retry.log"
last=$(tail -n 1 "$MOCK_RECORD"); [[ $last == *--dependency=afterok:* && $last != *"--dependency=afterok:${complete_branch[2]}"* ]]
# A failed stage submission is recorded without silently creating a new campaign.
accepted=$(wc -l < "$MOCK_RECORD")
if MOCK_FAIL_MATCH=N4L120_to44_b2_s2 bash N4_volume_benchmark/submit_N4_32to44_ubelix.sh > "$work/to44_partial_stage.log" 2>&1; then exit 1; fi
stage_partial=$(awk -F ': ' '/^N4 44-stream campaign records:/ {print $2}' "$work/to44_partial_stage.log")
[[ $(wc -l < "$stage_partial/jobs.tsv") == 13 && $(wc -l < "$MOCK_RECORD") == "$((accepted+12))" ]]
if bash "$retry" 120 "$stage_partial" > "$work/to44_incomplete_retry.log" 2>&1; then exit 1; fi
[[ $(wc -l < "$MOCK_RECORD") == "$((accepted+12))" ]]
echo "Passed: N4 32-to44 at L66/L90/L120, 36 unique fresh seeds, 15 simulation jobs, three analyses, nine staged L120 jobs, recovered old roots, immutable parents, legacy campaigns and dependency/partial-submission guards. Artifacts: $work"
