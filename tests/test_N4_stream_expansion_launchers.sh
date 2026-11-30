#!/bin/bash
# Local Slurm mocks, building on the previously tested L120 fixtures.
set -euo pipefail
fixture_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)
source "$fixture_dir/test_L120_proposal_expansion_launchers.sh"
for file in n4_stream_expansion_plan.sh submit_N4_stream_expansion_ubelix.sh analyze_N4_stream_expansion_ubelix.sh analyze_stream_expansion.py; do
    cp "$repo/N4_volume_benchmark/$file" "$project/N4_volume_benchmark/"
    if [[ $file == *.sh ]]; then bash -n "$project/N4_volume_benchmark/$file"; fi
    ! LC_ALL=C grep -q $'\r' "$project/N4_volume_benchmark/$file"
done
for spec in '98003 23615821' '98006 23615824' '98009 23615827' '98012 23615830'; do
    read -r from to <<< "$spec"
    cp -a "$scratch/ns_N4_beta0p7_volume_benchmark/L120/job_$from" "$scratch/ns_N4_beta0p7_volume_benchmark/L120/job_$to"
done
source "$project/N4_volume_benchmark/n4_stream_expansion_plan.sh"
for lattice in 66 90; do
    n4_expansion_plan "$lattice"; index=0
    for id in "${old_ids[@]}"; do
        root="$scratch/ns_N4_beta0p7_volume_benchmark/L$L/job_$id"
        mkdir -p "$root"; touch "$root/completed"; echo "$L" > "$root/lattice"; echo 4 > "$root/tasks"
        cp "$work/ns_binary" "$root/cpn_ns_N4"
        for run in 0 1 2 3; do
            path="$root/run_$run"; mkdir "$path"
            seed=$((L*1000000+1000+4*index+run))
            awk -v l="$L" -v p="$proposals" -v depth="$depth" -v seed="$seed" '
                $1=="size" {print $1,l,l; next} $1=="num_single_site_stoc_upd" {print $1,p; next}
                $1=="num_ns_meas" {print $1,depth+1; next} $1=="rng_seed" {print $1,seed; next} {print}
            ' "$project/$template/run_0" > "$path/input.conf"
            for file in dati.dat topo.dat acceptance_rate.dat; do echo mock > "$path/$file"; done
            echo 'Theory: 2d CP^{N-1} model with N = 4' > "$path/log.dat"
        done
        index=$((index+1))
    done
    mc="$scratch/$mc_group/job_$mc_id"; mkdir -p "$mc"; touch "$mc/completed"
    # The historical L66 MCMC launcher writes neither marker.
    if ((L!=66)); then echo "$L" > "$mc/lattice"; echo 3 > "$mc/tasks"; fi
    for run in 0 1 2; do
        path="$mc/run_$run"; mkdir "$path"
        awk -v l="$L" -v b="$reference_beta" -v seed="$((L*10000+run+1))" '
            $1=="size" {print $1,l,l; next} $1=="beta" {print $1,b; next} $1=="rng_seed" {print $1,seed; next} {print}
        ' "$project/N4_volume_benchmark/mcmc_120_N4_beta1p0_3x100k/run_0.conf" > "$path/input.conf"
        for file in dati.dat topo.dat; do echo mock > "$path/$file"; done
        echo 'Theory: 2d CP^{N-1} model with N = 4' > "$path/log.dat"
    done
done
# Exercise the inherited L90 branch as 140k + 70k.
parent="$scratch/ns_N4_beta0p7_volume_benchmark/L90/job_22779059"
mkdir -p "$parent"
for run in 0 1 2 3; do
    leaf="$scratch/ns_N4_beta0p7_volume_benchmark/L90/job_22810844/run_$run"
    cp -a "$leaf" "$parent/run_$run"
    sed -i 's/num_ns_meas 210001/num_ns_meas 140001/' "$parent/run_$run/input.conf"
    sed -i -e 's/num_ns_meas 210001/num_ns_meas 70001/' -e 's/^start 1/start 2/' -e 's/^rng_start 0/rng_start 1/' "$leaf/input.conf"
    echo "../../job_22779059/run_$run" > "$leaf/parent_run"
done
cat > "$work/bin/sbatch" <<'SH'
#!/bin/bash
set -euo pipefail
[[ ! -v SBATCH_NTASKS && ! -v SBATCH_TIMELIMIT ]]
if [[ -n ${MOCK_FAIL_MATCH:-} && $* == *"$MOCK_FAIL_MATCH"* ]]; then exit 1; fi
id=$((99001+$(wc -l < "$MOCK_RECORD")))
printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$id" "${NS_STOC:-}" "${NS_INIT_SWEEPS:-}" "${NS_INIT_SPACING:-}" "${NS_SEED_BASE:-}" "${NS_EXECUTABLE:-}" "$*" >> "$MOCK_RECORD"
echo "$id;mockcluster"
SH
cat > "$work/bin/od" <<'SH'
#!/bin/bash
n=$(cat "$MOCK_RANDOM_COUNT"); echo "$((n+1))" > "$MOCK_RANDOM_COUNT"
words=(99 2126073773 200000000 66001000 660000 800000000 800000000 900000000 1000000000 1100000000 1200000000 1300000000 1400000000 1500000000)
if ((n<14)); then echo "${words[$n]}"; else echo "$((1600000000+n*100))"; fi
SH
chmod +x "$work/bin/"{sbatch,od}
: > "$MOCK_RECORD"; : > "$MOCK_ANALYSIS"; echo 0 > "$MOCK_RANDOM_COUNT"
SBATCH_NTASKS=1 SBATCH_TIMELIMIT=1 NS_STOC=1 NS_EXECUTABLE=/missing \
    bash N4_volume_benchmark/submit_N4_stream_expansion_ubelix.sh > "$work/all_submit.log"
campaign=$(awk -F ': ' '/^N4 stream-expansion campaign records:/ {print $2}' "$work/all_submit.log")
[[ $(wc -l < "$MOCK_RECORD") == 15 && $(wc -l < "$campaign/jobs.tsv") == 16 ]]
[[ $(wc -l < "$campaign/planned_seeds.tsv") == 33 && $(wc -l < "$campaign/existing_streams.tsv") == 73 ]]
awk -F '\t' 'NR==FNR {if(FNR>1) used[$2]=1; next} FNR>1 {if($4<=0 || $4>=2147483399 || used[$4]++) exit 1; count[$1]++; n++}
    END {if(n!=32 || count[66]!=12 || count[90]!=12 || count[120]!=8) exit 1}' "$campaign/excluded_seeds.tsv" "$campaign/planned_seeds.tsv"
grep -q -- '--dependency=afterok:99001:99002:99003.*analyze_N4_stream_expansion_ubelix.sh 66 99001 99002 99003' "$MOCK_RECORD"
grep -q -- '--dependency=afterok:99005:99006:99007.*analyze_N4_stream_expansion_ubelix.sh 90 99005 99006 99007' "$MOCK_RECORD"
grep -q -- '--dependency=afterok:99011:99014.*analyze_N4_stream_expansion_ubelix.sh 120 99011 99014' "$MOCK_RECORD"
awk -F '\t' 'NR==10 || NR==11 || NR==13 || NR==14 {for(i=2;i<=6;i++) if($i!="") exit 1}' "$MOCK_RECORD"
export SLURM_NTASKS=4 SLURM_CPUS_PER_TASK=1
for lattice in 66 90 120; do
    n4_expansion_plan "$lattice"
    before=$(sha256sum "$scratch/ns_N4_beta0p7_volume_benchmark/L$L/job_${old_ids[0]}/run_0/input.conf")
    for ((batch=1;batch<=batches;batch++)); do
        base=$(awk -F '\t' -v l="$L" -v b="$batch" '$1==l && $2==b && $3==0 {print $4}' "$campaign/planned_seeds.tsv")
        parent=; stage=0
        for updates in "${segments[@]}"; do
            stage=$((stage+1)); id=$(awk -F '\t' -v l="$L" -v role="fresh${batch}_stage$stage" '$1==l && $2==role {print $3}' "$campaign/jobs.tsv")
            root="$scratch/ns_N4_beta0p7_volume_benchmark/L$L/job_$id"
            if [[ -z $parent ]]; then
                NS_STOC="$proposals" NS_INIT_SWEEPS=20 NS_INIT_SPACING=8 NS_SEED_BASE="$base" \
                    NS_EXECUTABLE="$scratch/ns_N4_beta0p7_volume_benchmark/L$L/job_${old_ids[0]}/cpn_ns_N4" \
                    SLURM_JOB_ID=$id bash N4_volume_benchmark/run_ubelix.sh "$L" "$updates" > "$work/volume${L}_${batch}_${stage}.log"
                start=1 rng=0
            else
                saved=$(sha256sum "$parent/run_0/rng_state.dat")
                env -u NS_STOC -u NS_INIT_SWEEPS -u NS_INIT_SPACING -u NS_SEED_BASE -u NS_EXECUTABLE \
                    SLURM_JOB_ID=$id bash N4_volume_benchmark/run_ubelix.sh "$L" "$updates" "$parent" > "$work/volume${L}_${batch}_${stage}.log"
                [[ $(sha256sum "$parent/run_0/rng_state.dat") == "$saved" ]]
                start=2 rng=1
            fi
            [[ -f "$root/completed" ]]
            for run in 0 1 2 3; do
                awk -v l="$L" -v p="$proposals" -v n="$((updates+1))" -v s="$((base+run))" -v start="$start" -v rng="$rng" '
                    {v[$1]=$2; w[$1]=$3} END {exit !(v["size"]==l && w["size"]==l && v["num_ns_meas"]==n &&
                    v["num_single_site_stoc_upd"]==p && v["rng_seed"]==s && v["start"]==start && v["rng_start"]==rng &&
                    v["num_MC_step"]==20 && v["meas_every"]==8)}' "$root/run_$run/input.conf"
                if [[ -n $parent ]]; then [[ $(realpath "$root/run_$run/$(cat "$root/run_$run/parent_run")") == "$parent/run_$run" ]]; fi
            done
            parent=$root
        done
    done
    [[ $(sha256sum "$scratch/ns_N4_beta0p7_volume_benchmark/L$L/job_${old_ids[0]}/run_0/input.conf") == "$before" ]]
    analysis_id=$(awk -F '\t' -v l="$L" '$1==l && $2=="analysis" {print $3}' "$campaign/jobs.tsv")
    mapfile -t leaves < <(awk -F '\t' -v l="$L" -v d="$depth" '$1==l && $2!="analysis" && $7==d {print $3}' "$campaign/jobs.tsv")
    SLURM_NTASKS=1 SLURM_JOB_ID=$analysis_id bash N4_volume_benchmark/analyze_N4_stream_expansion_ubelix.sh "$L" "${leaves[@]}" > "$work/volume${L}_analysis.log"
    [[ -f "$project/N4_L${L}_res/streams${total_count}_p${proposals}_analysis_$analysis_id/completed" ]]
done
grep -q -- '--lattice 66 --proposals 26136 --updates 110000 --expected-old 12 --expected-fresh 12 --reference-beta 0.9' "$MOCK_ANALYSIS"
grep -q -- '--lattice 90 --proposals 48600 --updates 210000 --expected-old 12 --expected-fresh 12 --reference-beta 0.95' "$MOCK_ANALYSIS"
grep -q -- '--lattice 120 --proposals 172800 --updates 300000 --expected-old 24 --expected-fresh 8 --reference-beta 1.0' "$MOCK_ANALYSIS"
mc66="$scratch/mcmc_66_N4_beta0p9_3x100k/job_22587511"
echo 90 > "$mc66/lattice"
if bash N4_volume_benchmark/submit_N4_stream_expansion_ubelix.sh > "$work/bad_mc_marker.log" 2>&1; then exit 1; fi
grep -q 'Wrong MCMC lattice marker' "$work/bad_mc_marker.log"
rm "$mc66/lattice"
echo 4 > "$mc66/tasks"
if bash N4_volume_benchmark/submit_N4_stream_expansion_ubelix.sh > "$work/bad_mc_tasks.log" 2>&1; then exit 1; fi
grep -q 'Wrong MCMC task marker' "$work/bad_mc_tasks.log"
rm "$mc66/tasks"
cp "$mc66/run_0/input.conf" "$work/mc66.saved"
sed -i 's/^size 66 66/size 90 90/' "$mc66/run_0/input.conf"
if bash N4_volume_benchmark/submit_N4_stream_expansion_ubelix.sh > "$work/bad_mc_config.log" 2>&1; then exit 1; fi
grep -q 'Wrong MCMC config' "$work/bad_mc_config.log"
cp "$work/mc66.saved" "$mc66/run_0/input.conf"
mv "$mc66/run_2" "$work/mc66_run2"
if bash N4_volume_benchmark/submit_N4_stream_expansion_ubelix.sh > "$work/bad_mc_count.log" 2>&1; then exit 1; fi
grep -q 'Expected three MCMC run directories' "$work/bad_mc_count.log"
mv "$work/mc66_run2" "$mc66/run_2"
[[ $(wc -l < "$MOCK_RECORD") == 15 ]]
cfg="$scratch/ns_N4_beta0p7_volume_benchmark/L66/job_22587433/run_0/input.conf"
cp "$cfg" "$work/old66.saved"; sed -i 's/num_ns_meas 110001/num_ns_meas 110000/' "$cfg"
if bash N4_volume_benchmark/submit_N4_stream_expansion_ubelix.sh > "$work/bad66.log" 2>&1; then exit 1; fi
cp "$work/old66.saved" "$cfg"
[[ $(wc -l < "$MOCK_RECORD") == 15 ]]
if MOCK_FAIL_MATCH=N4L90_add_b2_s1 bash N4_volume_benchmark/submit_N4_stream_expansion_ubelix.sh > "$work/all_partial.log" 2>&1; then exit 1; fi
partial=$(awk -F ': ' '/^N4 stream-expansion campaign records:/ {print $2}' "$work/all_partial.log")
[[ $(wc -l < "$partial/jobs.tsv") == 6 && $(wc -l < "$MOCK_RECORD") == 20 ]]
echo "Passed: L66/L90 12-to24, L120 24-to32, 32 fresh seeds, 12 simulation jobs, three independent dependent analyses, parameters/checkpoints/dependencies and failure records. Mock artifacts: $work"
