#!/bin/bash
set -euo pipefail
repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)
work=$(mktemp -d /tmp/cpn-L90-nodefail.XXXXXXXX)
project="$work/project"; scratch="$work/scratch"
mkdir -p "$project/N4_volume_benchmark/stream_expansion.tNmGFo" "$work/bin"
cp "$repo/N4_volume_benchmark/recover_L90_nodefail_24165974_ubelix.sh" "$project/N4_volume_benchmark/"
touch "$project/N4_volume_benchmark/stream_expansion.tNmGFo/jobs.tsv"
echo header > "$project/N4_volume_benchmark/stream_expansion.tNmGFo/jobs.tsv"
for id in 24165975 24165976; do
    root="$scratch/ns_N4_beta0p7_volume_benchmark/L90/job_$id"
    mkdir -p "$root"; touch "$root/completed"; echo 90 > "$root/lattice"; echo 4 > "$root/tasks"
done
failed="$scratch/ns_N4_beta0p7_volume_benchmark/L90/job_24165974"
original="$scratch/ns_N4_beta0p7_volume_benchmark/L90/job_22810844"
mkdir -p "$original" "$failed"
printf '#!/bin/bash\necho "Compiled with N = 4"\n' > "$original/cpn_ns_N4"
chmod +x "$original/cpn_ns_N4"; cp "$original/cpn_ns_N4" "$failed/cpn_ns_N4"
for run in 0 1 2 3; do
    mkdir "$failed/run_$run"
    cat > "$failed/run_$run/input.conf" <<EOF
size 90 90
beta 0.7
theta 0
num_live_pts 50
num_single_site_stoc_upd 48600
num_ns_meas 210001
num_MC_step 20
meas_every 8
rng_seed $((955605182+run))
start 1
rng_start 0
EOF
done
cat > "$work/bin/sacct" <<'SH'
#!/bin/bash
printf '24165974|%s|\n24165975|COMPLETED|\n24165976|COMPLETED|\n24165977|PENDING|\n' "${MOCK_FAILED_STATE:-NODE_FAIL}"
SH
cat > "$work/bin/sbatch" <<'SH'
#!/bin/bash
set -euo pipefail
[[ ! -v SBATCH_NTASKS ]]
if [[ ${MOCK_FAIL_ANALYSIS:-0} == 1 && $* == *analyze_N4* ]]; then exit 1; fi
id=$((25000001+$(wc -l < "$MOCK_RECORD")))
printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$id" "${NS_STOC:-}" "${NS_SEED_BASE:-}" "${NS_INIT_SWEEPS:-}" "${NS_INIT_SPACING:-}" "$*" >> "$MOCK_RECORD"
echo "$id;mock"
SH
cat > "$work/bin/scancel" <<'SH'
#!/bin/bash
printf '%s\n' "$*" >> "$MOCK_CANCEL"
SH
printf '#!/bin/bash\nexit 0\n' > "$work/bin/module"
chmod +x "$work/bin/"*
export PATH="$work/bin:$PATH" NS_SCRATCH="$scratch" MOCK_RECORD="$work/submissions" MOCK_CANCEL="$work/cancellations"
: > "$MOCK_RECORD"; : > "$MOCK_CANCEL"
cd "$project"
helper=N4_volume_benchmark/recover_L90_nodefail_24165974_ubelix.sh
if MOCK_FAILED_STATE=RUNNING bash "$helper" > "$work/bad_state.log" 2>&1; then exit 1; fi
[[ ! -s $MOCK_RECORD && ! -s $MOCK_CANCEL ]]
SBATCH_NTASKS=1 bash "$helper" > "$work/success.log"
recovery=N4_volume_benchmark/stream_expansion.tNmGFo/L90_nodefail_24165974_recovery
[[ $(wc -l < "$MOCK_RECORD") == 2 && $(wc -l < "$recovery/jobs.tsv") == 3 ]]
grep -q $'25000001\t48600\t955605182\t20\t8\t.*--ntasks=4.*run_ubelix.sh 90 210000' "$MOCK_RECORD"
grep -q -- '--dependency=afterok:25000001:24165975:24165976.*analyze_N4_stream_expansion_ubelix.sh 90 25000001 24165975 24165976' "$MOCK_RECORD"
[[ $(cat "$MOCK_CANCEL") == '--state=PENDING 24165977' ]]
if bash "$helper" > "$work/duplicate.log" 2>&1; then exit 1; fi
[[ $(wc -l < "$MOCK_RECORD") == 2 ]]
mv "$recovery" "$work/success_records"
if MOCK_FAIL_ANALYSIS=1 bash "$helper" > "$work/partial.log" 2>&1; then exit 1; fi
[[ $(wc -l < "$MOCK_RECORD") == 3 && $(wc -l < "$recovery/jobs.tsv") == 2 ]]
[[ -s "$recovery/retry_analysis.txt" && $(wc -l < "$MOCK_CANCEL") == 1 ]]
if bash "$helper" > "$work/duplicate_partial.log" 2>&1; then exit 1; fi
[[ $(wc -l < "$MOCK_RECORD") == 3 ]]
echo "Passed: L90 recovery replaces only failed batch, preserves seeds, reuses completed batches, replaces dependency, guards duplicate/partial submissions. Artifacts: $work"
