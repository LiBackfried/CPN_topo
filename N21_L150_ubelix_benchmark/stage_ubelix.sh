#!/bin/bash
#SBATCH --account=gratis
#SBATCH --partition=epyc2
#SBATCH --qos=job_gratis
#SBATCH --cpus-per-task=1
#SBATCH --no-requeue
#SBATCH --mail-user=liane.backfried@unibe.ch
#SBATCH --mail-type=END,FAIL
set -euo pipefail
export LC_ALL=C OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 MPLBACKEND=Agg
fail() { echo "$*" >&2; exit 1; }
[[ ${SLURM_JOB_ID:-} =~ ^[1-9][0-9]*$ && ${SLURM_CPUS_PER_TASK:-} == 1 ]] ||
    fail 'Use sbatch via the L150 submission driver.'
role=$1
campaign=$(cd "$2" && pwd -P)
snapshot="$campaign/snapshot"
(cd "$snapshot"; sha256sum -c --status sources.sha256)
module purge
if [[ $role == analyze ]]; then
    [[ $# == 3 && $SLURM_NTASKS == 1 && $3 =~ ^[1-9][0-9]*$ ]]
    module load Python SciPy-bundle matplotlib
    python_bin=$(type -P python3 || type -P python)
    output="${SLURM_SUBMIT_DIR:?Submit from CPN_topo.}/N21_benchmark_results/L150_stage_$SLURM_JOB_ID"
    srun --input=none --export=ALL --ntasks=1 --cpus-per-task=1 "$python_bin" \
        "$snapshot/analyze_stage.py" "$campaign/job_$3" "$output"
    exit
fi

[[ $role == run && $# == 4 && $SLURM_NTASKS == 4 ]]
[[ $3 =~ ^(0|[1-9][0-9]*)$ && $4 =~ ^[1-9][0-9]{0,6}$ ]]
parent_id=$3 total=$4
resume=0 previous=0
if (( parent_id )); then
    parent="$campaign/job_$parent_id"
    [[ -f $parent/completed ]] || fail "Incomplete parent stage: $parent"
    previous=$(<"$parent/total_updates.txt")
    [[ $previous =~ ^[1-9][0-9]{0,6}$ ]]
    resume=1
else
    [[ $total == 500 ]] || fail 'The fresh stage uses 500 updates.'
fi
(( total > previous )) || fail 'The requested total must exceed the parent depth.'
steps=$((total-previous))
module load OpenSSL/1.1
executable="$snapshot/cpn_ns_L150_N21"
info=$("$executable" 2>&1 || true)
grep -Fxq 'Compiled with N = 21' <<< "$info" || fail 'Expected an N=21 executable.'

out="$campaign/job_$SLURM_JOB_ID"
mkdir "$out"
checkpoint=(live_energy.dat rng_state.dat conf.dat_live_{0..49})
declare -A used_seeds=()
for index in {0..3}; do
    run="$out/run_$index"
    mkdir "$run"
    if (( resume )); then
        source_run="$parent/run_$index"
        [[ -f $source_run/completed && -s $source_run/input.conf ]] || fail "Incomplete parent stream: $source_run"
        for file in "${checkpoint[@]}"; do
            [[ -s $source_run/$file ]] || fail "Missing checkpoint: $source_run/$file"
        done
        for live in {0..49}; do
            head -n1 "$source_run/conf.dat_live_$live" | awk '{exit !($2==21 && $3==150 && $4==150)}' ||
                fail "Invalid checkpoint header in $source_run/conf.dat_live_$live"
        done
        [[ $(awk 'NF && $1 !~ /^#/ {n++} END {print n+0}' "$source_run/live_energy.dat") == 50 ]] ||
            fail "Expected 50 live energies: $source_run/live_energy.dat"
        (
            cd "$source_run"
            cp -- "${checkpoint[@]}" "$run/"
        )
        awk -v meas="$((steps+1))" '
            $1=="start" {print $1,2; next}
            $1=="rng_start" {print $1,1; next}
            $1=="num_ns_meas" {print $1,meas; next}
            {print}
        ' "$source_run/input.conf" > "$run/input.conf"
        printf '%s\n' "$source_run" > "$run/parent_run"
    else
        seed=$((500000000 + 4*SLURM_JOB_ID + index))
        awk -v meas="$((steps+1))" -v seed="$seed" '
            $1=="size" {print $1,150,150; next}
            $1=="num_MC_step" {print $1,20000; next}
            $1=="meas_every" {print $1,4096; next}
            $1=="rng_seed" {print $1,seed; next}
            $1=="num_ns_meas" {print $1,meas; next}
            $1=="num_single_site_stoc_upd" {print $1,67500; next}
            {print}
        ' "$snapshot/input.template" > "$run/input.conf"
    fi
    seed=$(awk -v r="$resume" -v meas="$((steps+1))" '
        NF && $1 !~ /^#/ {if (seen[$1]++) bad=1; v[$1]=$2; w[$1]=$3}
        END {
            if (bad || v["size"]!=150 || w["size"]!=150 || v["beta"]!=0.6 || v["theta"]!=0 ||
                v["start"]!=1+r || v["rng_start"]!=r || v["num_ns_meas"]!=meas ||
                v["num_live_pts"]!=50 || v["num_single_site_stoc_upd"]!=67500 ||
                v["num_MC_step"]!=20000 || v["meas_every"]!=4096 || v["num_micro"]!=4 ||
                v["num_norm"]!=1 || v["num_cool_step"]!=50 || v["meas_cool_every"]!=5 ||
                v["num_replica"]!=1 || v["defect_size"]!=0 || v["hierarc_upd"]!=0 ||
                v["save_dead"]!=0 || v["conf_file"]!="conf.dat" || v["data_file"]!="dati.dat" ||
                v["topo_file"]!="topo.dat" || v["live_energy_file"]!="live_energy.dat" ||
                v["rng_state_file"]!="rng_state.dat" || v["log_file"]!="log.dat") exit 1
            print v["rng_seed"]
        }
    ' "$run/input.conf") || fail "Unexpected settings: $run/input.conf"
    [[ $seed =~ ^[1-9][0-9]{0,9}$ && ! -v used_seeds[$seed] ]] &&
        (( seed < 2147483399 )) || fail "Invalid or repeated seed: $seed"
    used_seeds[$seed]=1
done
printf '%s\n' "$total" > "$out/total_updates.txt"
printf '%s\n' "$steps" > "$out/segment_updates.txt"
srun --input=none --export=ALL --ntasks=4 --cpus-per-task=1 --cpu-bind=cores --kill-on-bad-exit=1 bash -c '
    set -euo pipefail
    cd "$1/run_$SLURM_PROCID"
    steps=$3
    hostname > node.txt
    awk -F ": " "/^model name/ {print \$2; exit}" /proc/cpuinfo >> node.txt
    /usr/bin/time -f "elapsed_seconds=%e\nmax_rss_kib=%M" -o timing.txt \
        "$2" input.conf > stdout.log 2> stderr.log
    awk -v n="$steps" "NF && \$1 !~ /^#/ {if (\$1 != ++i) bad=1} END {exit (bad || i!=n)}" acceptance_rate.dat
    awk -v n="$((steps+1))" "NF && \$1 !~ /^#/ {if (NF<4 || (i && \$2>last+1e-12)) bad=1; last=\$2; i++} END {exit (bad || i!=n)}" dati.dat
    awk -v n="$((11*(steps+1)))" "NF && \$1 !~ /^#/ {if (NF<5 || \$2 != (i%11)*5) bad=1; i++} END {exit (bad || i!=n)}" topo.dat
    for file in live_energy.dat rng_state.dat conf.dat_live_{0..49}; do [[ -s $file ]]; done
    [[ $(awk "NF && \$1 !~ /^#/ {n++} END {print n+0}" live_energy.dat) == 50 ]]
    grep -Fxq "Theory: 2d CP^{N-1} model with N = 21" log.dat
    grep -q "^#NS loop wall time:" stdout.log
    grep -q "^#Heatbath init wall time:" stdout.log
    if [[ ! -f parent_run ]]; then [[ $(wc -l < initial_live.csv) == 51 ]]; fi
    touch completed
' bash "$out" "$executable" "$steps"
touch "$out/completed"
echo "Completed four L150 streams at $total cumulative updates: $out"
