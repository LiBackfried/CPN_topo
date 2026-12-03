#!/bin/bash
# Extend the established local fixtures; all submissions/executables are mocks.
set -euo pipefail
fixture_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)
source "$fixture_dir/test_N4_stream_expansion_launchers.sh"
for file in submit_L66_L90_24to32_ubelix.sh retry_L66_L90_streams32_analysis_ubelix.sh; do
    cp "$repo/N4_volume_benchmark/$file" "$project/N4_volume_benchmark/"
    bash -n "$project/N4_volume_benchmark/$file"
done
for spec in '66 99001 24165967' '66 99002 24165969' '66 99003 24165970' \
    '90 99005 24211897' '90 99006 24165975' '90 99007 24165976'; do
    read -r lattice from to <<< "$spec"
    cp -a "$scratch/ns_N4_beta0p7_volume_benchmark/L$lattice/job_$from" "$scratch/ns_N4_beta0p7_volume_benchmark/L$lattice/job_$to"
done
cat > "$work/bin/sacct" <<'SH'
#!/bin/bash
for n in {1..30}; do printf '%s|%s|\n' "$((26000000+n))" "${MOCK_FRESH_STATE:-RUNNING}"; done
SH
cat > "$work/bin/sbatch" <<'SH'
#!/bin/bash
set -euo pipefail
[[ ! -v SBATCH_NTASKS && ! -v SBATCH_TIMELIMIT ]]
for arg in "$@"; do
    case $arg in --dependency=*225*|--dependency=*228*|--dependency=*241*|--dependency=*242*) exit 1 ;; esac
done
if [[ -n ${MOCK_FAIL_MATCH:-} && $* == *"$MOCK_FAIL_MATCH"* ]]; then exit 1; fi
id=$((26000001+$(wc -l < "$MOCK_RECORD")))
printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$id" "${NS_STOC:-}" "${NS_INIT_SWEEPS:-}" "${NS_INIT_SPACING:-}" "${NS_SEED_BASE:-}" "${NS_EXECUTABLE:-}" "$*" >> "$MOCK_RECORD"
echo "$id;mockcluster"
SH
cat > "$work/bin/od" <<'SH'
#!/bin/bash
n=$(cat "$MOCK_RANDOM_COUNT"); echo "$((n+1))" > "$MOCK_RANDOM_COUNT"
words=(66000999 2126073773 2010000000 2010000000 2020000000 2030000000 2040000000)
if ((n<7)); then echo "${words[$n]}"; else echo "$((2050000000+n*100))"; fi
SH
chmod +x "$work/bin/"{sacct,sbatch,od}
: > "$MOCK_RECORD"; : > "$MOCK_ANALYSIS"; echo 0 > "$MOCK_RANDOM_COUNT"
# All old inputs must pass before even the first L66 submission.
cfg="$scratch/ns_N4_beta0p7_volume_benchmark/L90/job_24211897/run_0/input.conf"
cp "$cfg" "$work/to32_old90.saved"
sed -i 's/num_ns_meas 210001/num_ns_meas 210000/' "$cfg"
if bash N4_volume_benchmark/submit_L66_L90_24to32_ubelix.sh > "$work/to32_bad_depth.log" 2>&1; then exit 1; fi
cp "$work/to32_old90.saved" "$cfg"
[[ ! -s $MOCK_RECORD ]]
SBATCH_NTASKS=1 SBATCH_TIMELIMIT=1 NS_STOC=1 NS_EXECUTABLE=/missing \
    bash N4_volume_benchmark/submit_L66_L90_24to32_ubelix.sh > "$work/to32_submit.log"
campaign=$(awk -F ': ' '/^L66\/L90 32-stream campaign records:/ {print $2}' "$work/to32_submit.log")
[[ $(wc -l < "$MOCK_RECORD") == 6 && $(wc -l < "$campaign/jobs.tsv") == 7 ]]
[[ $(wc -l < "$campaign/existing_streams.tsv") == 49 && $(wc -l < "$campaign/planned_seeds.tsv") == 17 ]]
awk -F '\t' 'NR==FNR {if(FNR>1) used[$2]=1; next} FNR>1 {if($4<=0 || $4>=2147483399 || used[$4]++) exit 1; count[$1]++}
    END {if(count[66]!=8 || count[90]!=8) exit 1}' "$campaign/excluded_seeds.tsv" "$campaign/planned_seeds.tsv"
grep -q -- '--dependency=afterok:26000001:26000002 .*analyze_N4_stream_expansion_ubelix.sh --to32 66 26000001 26000002' "$MOCK_RECORD"
grep -q -- '--dependency=afterok:26000004:26000005 .*analyze_N4_stream_expansion_ubelix.sh --to32 90 26000004 26000005' "$MOCK_RECORD"
grep -q $'90\t24211897\t' "$campaign/existing_streams.tsv"
! grep -q '24165974' "$campaign/existing_streams.tsv"
export SLURM_NTASKS=4 SLURM_CPUS_PER_TASK=1
for lattice in 66 90; do
    n4_32_stream_plan "$lattice"
    [[ $old_count == 24 && $fresh_count == 8 && $total_count == 32 && ${#old_ids[@]} == 6 ]]
    before=$(sha256sum "$scratch/ns_N4_beta0p7_volume_benchmark/L$L/job_${old_ids[3]}/run_0/input.conf")
    for batch in 1 2; do
        id=$(awk -F '\t' -v l="$L" -v role="fresh$batch" '$1==l && $2==role {print $3}' "$campaign/jobs.tsv")
        seed_base=$(awk -F '\t' -v l="$L" -v b="$batch" '$1==l && $2==b && $3==0 {print $4}' "$campaign/planned_seeds.tsv")
        NS_STOC="$proposals" NS_INIT_SWEEPS=20 NS_INIT_SPACING=8 NS_SEED_BASE="$seed_base" \
            NS_EXECUTABLE="$scratch/ns_N4_beta0p7_volume_benchmark/L$L/job_${old_ids[0]}/cpn_ns_N4" \
            SLURM_JOB_ID=$id bash N4_volume_benchmark/run_ubelix.sh "$L" "$depth" > "$work/to32_L${L}_b${batch}.log"
        root="$scratch/ns_N4_beta0p7_volume_benchmark/L$L/job_$id"
        [[ -f "$root/completed" ]]
        for run in 0 1 2 3; do
            awk -v l="$L" -v p="$proposals" -v n="$((depth+1))" -v s="$((seed_base+run))" '
                {v[$1]=$2; w[$1]=$3} END {exit !(v["size"]==l && w["size"]==l && v["num_ns_meas"]==n &&
                v["num_single_site_stoc_upd"]==p && v["rng_seed"]==s && v["start"]==1 && v["rng_start"]==0 &&
                v["num_MC_step"]==20 && v["meas_every"]==8)}' "$root/run_$run/input.conf"
        done
    done
    [[ $(sha256sum "$scratch/ns_N4_beta0p7_volume_benchmark/L$L/job_${old_ids[3]}/run_0/input.conf") == "$before" ]]
    analysis_id=$(awk -F '\t' -v l="$L" '$1==l && $2=="analysis" {print $3}' "$campaign/jobs.tsv")
    mapfile -t leaves < <(awk -F '\t' -v l="$L" '$1==l && $2~/^fresh/ {print $3}' "$campaign/jobs.tsv")
    SLURM_NTASKS=1 SLURM_JOB_ID=$analysis_id bash N4_volume_benchmark/analyze_N4_stream_expansion_ubelix.sh --to32 "$L" "${leaves[@]}" > "$work/to32_L${L}_analysis.log"
    [[ -f "$project/N4_L${L}_res/streams32_p${proposals}_analysis_$analysis_id/completed" ]]
done
grep -q -- '--lattice 66 --proposals 26136 --updates 110000 --expected-old 24 --expected-fresh 8 --reference-beta 0.9' "$MOCK_ANALYSIS"
grep -q -- '--lattice 90 --proposals 48600 --updates 210000 --expected-old 24 --expected-fresh 8 --reference-beta 0.95' "$MOCK_ANALYSIS"
grep -q -- 'job_24211897.*--fresh' "$MOCK_ANALYSIS"
[[ $(grep -c -- '--subset-counts 8 16 24 --seed 20261202' "$MOCK_ANALYSIS") == 2 ]]
if SLURM_NTASKS=1 SLURM_JOB_ID=26000100 bash N4_volume_benchmark/analyze_N4_stream_expansion_ubelix.sh --to32 120 26000001 26000002 > "$work/no120.log" 2>&1; then exit 1; fi
# Guard duplicate analysis submission; then verify all-completed retry has no dependency.
retry=N4_volume_benchmark/retry_L66_L90_streams32_analysis_ubelix.sh
if bash "$retry" 66 "$campaign" > "$work/to32_duplicate.log" 2>&1; then exit 1; fi
[[ $(wc -l < "$MOCK_RECORD") == 6 ]]
awk -F '\t' '!($1==66 && $2=="analysis")' "$campaign/jobs.tsv" > "$work/without66analysis"
cp "$work/without66analysis" "$campaign/jobs.tsv"
bash "$retry" 66 "$campaign" > "$work/to32_complete_retry.log"
last=$(tail -n 1 "$MOCK_RECORD"); [[ $last != *--dependency=* && $last == *'--to32 66 26000001 26000002' ]]
# Partial submission preserves both simulations and an analysis-only retry command.
if MOCK_FAIL_MATCH='--to32 66' bash N4_volume_benchmark/submit_L66_L90_24to32_ubelix.sh > "$work/to32_partial.log" 2>&1; then exit 1; fi
partial=$(awk -F ': ' '/^L66\/L90 32-stream campaign records:/ {print $2}' "$work/to32_partial.log")
[[ $(wc -l < "$partial/jobs.tsv") == 3 && -s "$partial/retry_L66_analysis.txt" ]]
accepted=$(wc -l < "$MOCK_RECORD")
if MOCK_FRESH_STATE=NODE_FAIL bash "$retry" 66 "$partial" > "$work/to32_failed_prerequisite.log" 2>&1; then exit 1; fi
[[ $(wc -l < "$MOCK_RECORD") == "$accepted" ]]
# Retrying after only one batch completes must depend on the other one only.
mapfile -t partial_leaves < <(awk -F '\t' '$1==66 && $2~/^fresh/ {print $3}' "$partial/jobs.tsv")
root="$scratch/ns_N4_beta0p7_volume_benchmark/L66/job_${partial_leaves[0]}"
mkdir "$root"; touch "$root/completed"; echo 66 > "$root/lattice"; echo 4 > "$root/tasks"
bash "$partial/retry_L66_analysis.txt" > "$work/to32_partial_retry.log"
[[ $(wc -l < "$MOCK_RECORD") == "$((accepted+1))" ]]
last=$(tail -n 1 "$MOCK_RECORD"); [[ $last == *"--dependency=afterok:${partial_leaves[1]} "* && $last != *"--dependency=afterok:${partial_leaves[0]}"* ]]
echo "Passed: L66/L90 24-to32, 16 distinct new seeds, four fresh jobs, two independent analyses, recovered L90 inputs, legacy plans, worker parameters, completed-only retries and partial/failed submission guards. Artifacts: $work"
