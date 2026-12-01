#!/bin/bash
#SBATCH --account=gratis
#SBATCH --partition=epyc2
#SBATCH --qos=job_gratis
#SBATCH --cpus-per-task=1
#SBATCH --no-requeue
#SBATCH --mail-user=liane.backfried@unibe.ch
#SBATCH --mail-type=END,FAIL
set -euo pipefail
export LC_ALL=C MPLBACKEND=Agg OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1
[[ ${SLURM_JOB_ID:-} =~ ^[1-9][0-9]*$ && ${SLURM_CPUS_PER_TASK:-} == 1 ]]
role=$1
campaign=$(cd "$2" && pwd -P)
snapshot="$campaign/snapshot"
binary="$snapshot/cpn_ns_fixed_N21"
(cd "$snapshot"; sha256sum -c sources.sha256)
module purge
if [[ $role == run ]]; then
    [[ $# == 4 && $SLURM_NTASKS == 4 && $3 =~ ^[0-2]$ && ( $4 == 4 || $4 == 8 ) ]]
    module load OpenSSL/1.1
    [[ -f $campaign/prepared/completed ]]
    mapfile -t cutoffs < "$campaign/prepared/cutoffs.txt"
    [[ ${#cutoffs[@]} == 3 ]]
    cutoff=${cutoffs[$3]} sweeps=$4 seed_base=$((700000000 + 4*SLURM_JOB_ID))
    (( seed_base + 3 < 2147483399 ))
    out="$campaign/job_$SLURM_JOB_ID"
    mkdir "$out"
    for index in {0..3}; do
        run="$out/run_$index"
        [[ -s $campaign/prepared/start_$index.conf ]]
        mkdir "$run"
        awk -v sweeps="$sweeps" -v seed="$((seed_base+index))" '
            $1=="num_micro" {print $1,sweeps; next}
            $1=="rng_seed" {print $1,seed; next}
            {print}
        ' "$snapshot/probe.input" > "$run/input.conf"
    done
    srun --input=none --export=ALL --ntasks=4 --cpus-per-task=1 --cpu-bind=cores --kill-on-bad-exit=1 bash -c '
        set -euo pipefail
        cd "$1/run_$SLURM_PROCID"
        "$2" input.conf "$3/start_$SLURM_PROCID.conf" "$4" > history.csv
        [[ $(wc -l < history.csv) == 8002 ]]
    ' bash "$out" "$binary" "$campaign/prepared" "$cutoff"
    touch "$out/completed"
    exit
fi

[[ $SLURM_NTASKS == 1 ]]
if [[ $role == prepare ]]; then
    [[ $# == 3 ]]
    module load OpenSSL/1.1
    dest=$3
else
    [[ $# == 2 && $role == analyze ]]
    [[ -f $campaign/prepared/completed ]]
    results="${SLURM_SUBMIT_DIR:?Submit from the repository root.}/N21_benchmark_results"
    [[ -d $results ]]
    dest="$results/fixed_cutoff_$SLURM_JOB_ID"
fi
module load Python SciPy-bundle matplotlib
python_bin=$(type -P python3 || type -P python)
[[ $python_bin == /* ]]
"$python_bin" -c 'import numpy, scipy, matplotlib'
srun --input=none --export=ALL --ntasks=1 --cpus-per-task=1 "$python_bin" \
    "$snapshot/fixed_cutoff.py" "$role" "$campaign" "$dest"
if [[ $role == analyze ]]; then
    echo "Fixed-cutoff topology results: $dest"
fi
