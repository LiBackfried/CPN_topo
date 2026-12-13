#!/bin/bash
# Exercise the one-batch recovery without invoking real Slurm.
set -euo pipefail
repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)
script=recover_L120_batch4_24881419_ubelix.sh
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
project="$work/project"
campaign="$project/N4_volume_benchmark/streams72.9GBhYW"
mkdir -p "$work/bin" "$campaign"
cp "$repo/N4_volume_benchmark/"{"$script",n4_stream_expansion_plan.sh} "$project/N4_volume_benchmark/"
bash -n "$project/N4_volume_benchmark/$script"
echo mock > "$campaign/jobs.tsv"
export PATH="$work/bin:$PATH" NS_SCRATCH="$work/scratch" MOCK_ACTIONS="$work/actions"
: > "$MOCK_ACTIONS"
source "$project/N4_volume_benchmark/n4_stream_expansion_plan.sh"
n4_72_stream_plan 120
base="$NS_SCRATCH/ns_N4_beta0p7_volume_benchmark/L120"
for id in "${old_ids[@]}" {24881409..24881416} 24881418; do
    root="$base/job_$id"
    mkdir -p "$root"
    touch "$root/completed"
    printf '120\n' > "$root/lattice"
    printf '4\n' > "$root/tasks"
done
mc="$NS_SCRATCH/$mc_group/job_$mc_id"
mkdir -p "$mc"; touch "$mc/completed"
parent="$base/job_24881418"
touch "$parent/cpn_ns_N4"; chmod +x "$parent/cpn_ns_N4"
for run in 0 1 2 3; do
    leaf="$parent/run_$run"
    mkdir "$leaf"
    printf 'Theory: 2d CP^{N-1} model with N = 4\n' > "$leaf/log.dat"
    printf 'size 120 120\nbeta 0.7\ntheta 0\nnum_live_pts 50\nnum_single_site_stoc_upd 172800\nrng_seed %s\nnum_MC_step 20\nmeas_every 8\nnum_ns_meas 100001\nstart 1\nrng_start 0\n' "$((1651169767+run))" > "$leaf/input.conf"
    for file in dati.dat topo.dat acceptance_rate.dat live_energy.dat rng_state.dat conf.dat_live_{0..49}; do
        echo mock > "$leaf/$file"
    done
done
cat > "$work/bin/sacct" <<'SH'
#!/bin/bash
for id in {24881409..24881416} 24881418; do printf '%s|COMPLETED|0:0\n' "$id"; done
printf '%s\n' '24881417|RUNNING|0:0' '24881419|FAILED|1:0' '24881420|PENDING|0:0' '24881421|PENDING|0:0'
SH
cat > "$work/bin/sbatch" <<'SH'
#!/bin/bash
set -euo pipefail
if [[ $* == *run_ubelix.sh* ]]; then [[ ! -v NS_STOC && ! -v NS_SEED_BASE && ! -v NS_INIT_SWEEPS && ! -v NS_INIT_SPACING && ! -v NS_EXECUTABLE ]]; fi
id=$((31001001+$(wc -l < "$MOCK_ACTIONS")))
echo "submit $id $*" >> "$MOCK_ACTIONS"
echo "$id;testcluster"
SH
cat > "$work/bin/scancel" <<'SH'
#!/bin/bash
echo "cancel $*" >> "$MOCK_ACTIONS"
SH
chmod +x "$work/bin/"*
launcher="$project/N4_volume_benchmark/$script"
cp "$parent/run_3/conf.dat_live_49" "$work/checkpoint"
sed -i 's/1651169770/1651169771/' "$parent/run_3/input.conf"
if bash "$launcher" --submit > "$work/bad_seed.log" 2>&1; then exit 1; fi
grep -q 'Unexpected stage-1 config' "$work/bad_seed.log"
sed -i 's/1651169771/1651169770/' "$parent/run_3/input.conf"
: > "$parent/run_3/conf.dat_live_49"
if bash "$launcher" --submit > "$work/missing_checkpoint.log" 2>&1; then exit 1; fi
grep -q 'Missing live configuration' "$work/missing_checkpoint.log"
cp "$work/checkpoint" "$parent/run_3/conf.dat_live_49"
bash "$launcher" --check > "$work/check.log"
[[ ! -s $MOCK_ACTIONS ]]
NS_STOC=1 NS_SEED_BASE=1 NS_INIT_SWEEPS=1 NS_INIT_SPACING=1 NS_EXECUTABLE=/invalid bash "$launcher" --submit > "$work/submitted.log"
grep -q '^submit 31001001 .*run_ubelix.sh 120 100000 .*/job_24881418$' "$MOCK_ACTIONS"
grep -q '^submit 31001002 .*--dependency=afterok:31001001 .*run_ubelix.sh 120 100000 .*/job_31001001$' "$MOCK_ACTIONS"
grep -q '^submit 31001003 .*--dependency=afterok:24881417:31001002 .*--to72 120 24881411 24881414 24881417 31001002$' "$MOCK_ACTIONS"
[[ $(tail -n 2 "$MOCK_ACTIONS") == $'cancel --state=PENDING 24881421\ncancel --state=PENDING 24881420' ]]
[[ $(wc -l < "$campaign/L120_batch4_24881419_recovery/jobs.tsv") == 4 ]]
if bash "$launcher" --submit > "$work/duplicate.log" 2>&1; then exit 1; fi
[[ $(wc -l < "$MOCK_ACTIONS") == 5 ]]
echo 'Passed: read-only check, seed and checkpoint guards, two continuations, replacement analysis and duplicate guard.'
