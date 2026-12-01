#!/bin/bash
set -euo pipefail
repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)
work=$(mktemp -d /tmp/cpn-L120-nodefail.XXXXXXXX)
project="$work/project"; scratch="$work/scratch"
mkdir -p "$project/N4_volume_benchmark/stream_expansion.tNmGFo" "$work/bin"
for file in recover_L120_nodefail_24165980_ubelix.sh retry_L120_recovery_analysis_ubelix.sh run_ubelix.sh; do
    cp "$repo/N4_volume_benchmark/$file" "$project/N4_volume_benchmark/"
done
template=N4_L22_runs/ns_constraint_22_N4_beta0p7_10x50000_stoc1500/run_0
mkdir -p "$project/$(dirname "$template")"; cp "$repo/$template" "$project/$template"
echo header > "$project/N4_volume_benchmark/stream_expansion.tNmGFo/jobs.tsv"
base="$scratch/ns_N4_beta0p7_volume_benchmark/L120"
for id in 24165978 24165979 24165984; do
    root="$base/job_$id"; mkdir -p "$root"; touch "$root/completed"; echo 120 > "$root/lattice"; echo 4 > "$root/tasks"
done
parent="$base/job_24165979"
for run in 0 1 2 3; do
    first="$base/job_24165978/run_$run"; leaf="$parent/run_$run"
    mkdir "$first" "$leaf"
    awk -v seed="$((364179709+run))" '
        $1=="size" {print $1,120,120; next} $1=="rng_seed" {print $1,seed; next}
        $1=="num_single_site_stoc_upd" {print $1,172800; next} $1=="num_ns_meas" {print $1,100001; next}
        $1=="num_MC_step" {print $1,20; next} $1=="meas_every" {print $1,8; next} {print}
    ' "$project/$template" > "$first/input.conf"
    awk '$1=="start" {print $1,2; next} $1=="rng_start" {print $1,1; next} {print}' "$first/input.conf" > "$leaf/input.conf"
    echo "../../job_24165978/run_$run" > "$leaf/parent_run"
    for path in "$first" "$leaf"; do
        for file in dati.dat topo.dat acceptance_rate.dat; do echo mock > "$path/$file"; done
        echo 'Theory: 2d CP^{N-1} model with N = 4' > "$path/log.dat"
    done
    for file in live_energy.dat rng_state.dat; do echo checkpoint > "$leaf/$file"; done
    for live in {0..49}; do echo checkpoint > "$leaf/conf.dat_live_$live"; done
done
mkdir "$base/job_24165980"; echo failed-partial > "$base/job_24165980/partial.dat"
cat > "$parent/cpn_ns_N4" <<'SH'
#!/bin/bash
if [[ $# == 0 ]]; then echo 'Compiled with N = 4'; exit 0; fi
echo advanced > rng_state.dat
echo mock > dati.dat; echo mock > topo.dat
SH
chmod +x "$parent/cpn_ns_N4"
cat > "$work/bin/sacct" <<'SH'
#!/bin/bash
printf '24165978|COMPLETED|\n24165979|COMPLETED|\n24165980|%s|\n24165981|COMPLETED|\n24165983|COMPLETED|\n24165984|COMPLETED|\n24165985|%s|\n' "${MOCK_FAILED_STATE:-NODE_FAIL}" "${MOCK_OLD_ANALYSIS:-PENDING}"
printf '27000001|RUNNING|\n27000003|RUNNING|\n'
SH
cat > "$work/bin/sbatch" <<'SH'
#!/bin/bash
set -euo pipefail
[[ ! -v SBATCH_NTASKS ]]
for arg in "$@"; do case $arg in --dependency=*24165979*|--dependency=*24165984*) exit 1 ;; esac; done
if [[ $* == *run_ubelix.sh* && $* != *analyze_* ]]; then
    [[ ! -v NS_STOC && ! -v NS_INIT_SWEEPS && ! -v NS_INIT_SPACING && ! -v NS_SEED_BASE && ! -v NS_EXECUTABLE ]]
fi
if [[ ${MOCK_FAIL_ANALYSIS:-0} == 1 && $* == *analyze_N4* ]]; then exit 1; fi
id=$((27000001+$(wc -l < "$MOCK_RECORD")))
printf '%s\t%s\n' "$id" "$*" >> "$MOCK_RECORD"; echo "$id;mock"
SH
cat > "$work/bin/scancel" <<'SH'
#!/bin/bash
echo "$*" >> "$MOCK_CANCEL"
SH
cat > "$work/bin/srun" <<'SH'
#!/bin/bash
set -euo pipefail
while [[ $1 == --* ]]; do shift; done
for run in 0 1 2 3; do SLURM_PROCID=$run "$@"; done
SH
printf '#!/bin/bash\nexit 0\n' > "$work/bin/module"
chmod +x "$work/bin/"*
export PATH="$work/bin:$PATH" NS_SCRATCH="$scratch" MOCK_RECORD="$work/submissions" MOCK_CANCEL="$work/cancellations"
: > "$MOCK_RECORD"; : > "$MOCK_CANCEL"
cd "$project"
helper=N4_volume_benchmark/recover_L120_nodefail_24165980_ubelix.sh
if MOCK_FAILED_STATE=RUNNING bash "$helper" > "$work/bad_state.log" 2>&1; then exit 1; fi
mv "$parent/run_3/conf.dat_live_49" "$work/last_checkpoint"
if bash "$helper" > "$work/missing_checkpoint.log" 2>&1; then exit 1; fi
grep -q 'Missing checkpoint' "$work/missing_checkpoint.log"
mv "$work/last_checkpoint" "$parent/run_3/conf.dat_live_49"
[[ ! -s $MOCK_RECORD && ! -s $MOCK_CANCEL ]]
SBATCH_NTASKS=1 NS_STOC=1 NS_SEED_BASE=1 NS_EXECUTABLE=/missing NS_INIT_SWEEPS=1 NS_INIT_SPACING=1 \
    bash "$helper" > "$work/success.log"
recovery=N4_volume_benchmark/stream_expansion.tNmGFo/L120_nodefail_24165980_recovery
[[ $(wc -l < "$MOCK_RECORD") == 2 && $(wc -l < "$recovery/jobs.tsv") == 3 ]]
grep -q -- "--ntasks=4.*--time=12:00:00.*run_ubelix.sh 120 100000 $parent" "$MOCK_RECORD"
grep -q -- '--dependency=afterok:27000001 .*analyze_N4_stream_expansion_ubelix.sh 120 27000001 24165984' "$MOCK_RECORD"
[[ $(cat "$MOCK_CANCEL") == '--state=PENDING 24165985' ]]
# Execute the real continuation worker with a lightweight simulation stand-in.
before=$(find "$parent" -type f -print0 | sort -z | xargs -0 sha256sum)
SLURM_JOB_ID=27000001 SLURM_NTASKS=4 SLURM_CPUS_PER_TASK=1 SLURM_SUBMIT_DIR="$project" \
    bash N4_volume_benchmark/run_ubelix.sh 120 100000 "$parent" > "$work/worker.log"
[[ $(find "$parent" -type f -print0 | sort -z | xargs -0 sha256sum) == "$before" ]]
[[ $(cat "$base/job_24165980/partial.dat") == failed-partial && -f "$base/job_27000001/completed" ]]
for run in 0 1 2 3; do
    path="$base/job_27000001/run_$run"
    awk -v seed="$((364179709+run))" '{v[$1]=$2} END {exit !(v["num_ns_meas"]==100001 && v["start"]==2 &&
      v["rng_start"]==1 && v["rng_seed"]==seed && v["num_single_site_stoc_upd"]==172800)}' "$path/input.conf"
    [[ $(realpath "$path/$(cat "$path/parent_run")") == "$parent/run_$run" ]]
    [[ $(cat "$path/rng_state.dat") == advanced ]]
done
if bash "$helper" > "$work/duplicate.log" 2>&1; then exit 1; fi
[[ $(wc -l < "$MOCK_RECORD") == 2 ]]
mv "$recovery" "$work/success_records"
if MOCK_OLD_ANALYSIS=CANCELLED MOCK_FAIL_ANALYSIS=1 bash "$helper" > "$work/partial.log" 2>&1; then exit 1; fi
[[ $(wc -l < "$MOCK_RECORD") == 3 && $(wc -l < "$recovery/jobs.tsv") == 2 && $(wc -l < "$MOCK_CANCEL") == 1 ]]
retry=N4_volume_benchmark/retry_L120_recovery_analysis_ubelix.sh
bash "$retry" > "$work/retry.log"
[[ $(wc -l < "$MOCK_RECORD") == 4 ]]
if bash "$retry" > "$work/retry_duplicate.log" 2>&1; then exit 1; fi
[[ $(wc -l < "$MOCK_RECORD") == 4 ]]
head -n 2 "$recovery/jobs.tsv" > "$work/partial_records"; cp "$work/partial_records" "$recovery/jobs.tsv"
root="$base/job_27000003"; mkdir "$root"; touch "$root/completed"; echo 120 > "$root/lattice"; echo 4 > "$root/tasks"
bash "$retry" > "$work/retry_complete.log"
last=$(tail -n 1 "$MOCK_RECORD"); [[ $last != *--dependency=* && $last == *'120 27000003 24165984' ]]
echo "Passed: L120 repeats only final 100k, verifies all live checkpoints, preserves 200k parent/RNG and failed output, inherits seeds/settings, queues 32-stream analysis, guards duplicate/partial submissions and expired dependencies. Artifacts: $work"
