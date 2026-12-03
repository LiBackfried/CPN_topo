#!/bin/bash
# Reuse the campaign snapshot for a dependent analysis or a manual retry.
#SBATCH --job-name=N21_L72_analysis
#SBATCH --account=gratis
#SBATCH --partition=epyc2
#SBATCH --qos=job_gratis
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem-per-cpu=8G
#SBATCH --time=02:00:00
#SBATCH --no-requeue
#SBATCH --mail-user=liane.backfried@unibe.ch
#SBATCH --mail-type=END,FAIL
set -euo pipefail
export LC_ALL=C MPLBACKEND=Agg OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1
fail() { echo "$*" >&2; exit 1; }
[[ $# == 1 && ${SLURM_JOB_ID:-} =~ ^[1-9][0-9]*$ && ${SLURM_NTASKS:-} == 1 &&
   ${SLURM_CPUS_PER_TASK:-} == 1 ]] || fail 'Submit with sbatch from the CPN_topo checkout.'
campaign=$(cd "$1" && pwd -P)
snapshot="$campaign/snapshot"
repo=$(cd "${SLURM_SUBMIT_DIR:?Submit from the CPN_topo checkout.}" && pwd -P)
[[ -d $repo/N21_benchmark_results && -f $repo/analyze_nested_sampling.py ]] ||
    fail 'Expected a CPN_topo worktree for the results.'
(cd "$snapshot"; sha256sum -c scripts.sha256)
output="$repo/N21_benchmark_results/production_$SLURM_JOB_ID"
plot_export="$campaign/charge_depth_$SLURM_JOB_ID"
mkdir "$output"

module purge
module load Python SciPy-bundle matplotlib
python_bin=$(type -P python3 || type -P python)
[[ $python_bin == /* ]] || fail 'Python must resolve to an absolute path.'
"$python_bin" -c 'import numpy, scipy, matplotlib'
step=(srun --input=none --export=ALL --ntasks=1 --cpus-per-task=1 "$python_bin")
"${step[@]}" "$snapshot/summarize.py" "$campaign" "$output" --long-prior
mapfile -t fresh_runs < <(awk -F '\t' 'NR>1 { print $5 }' "$campaign/jobs.tsv")
runs=("${fresh_runs[@]}")
if [[ -f $campaign/baseline_campaign.txt ]]; then
    mapfile -t old_runs < <(awk -F '\t' 'NR>1 { print $5 }' "$campaign/baseline_jobs.tsv")
    runs=("${old_runs[@]}" "${fresh_runs[@]}")
fi
scan_depth() {
    local dest=$1
    shift
    "${step[@]}" "$snapshot/N4_volume_benchmark/scan_depth.py" "$@" \
        --cpn-n 21 --source-beta 0.60 --targets 0.60 0.61 --updates 2000 3500 5000 \
        --cooling-step 25 --topology-observables --bootstrap 500 --seed 20261124 > "$dest"
    [[ -s $dest ]]
}
scan_depth "$output/depth.csv" "${runs[@]}"
if [[ -f $campaign/baseline_campaign.txt ]]; then
    scan_depth "$output/fresh8_depth.csv" "${fresh_runs[@]}"
fi
"${step[@]}" "$snapshot/N4_volume_benchmark/plot_L120_charge_evolution.py" analyze \
    --ns "${runs[@]}" --cpn-n 21 --lattice 72 --proposals 31000 --updates 5000 \
    --source-beta 0.60 --target-beta 0.61 --cooling-step 25 --output "$plot_export"
[[ -f $plot_export/completed && -s $plot_export/plots/charge_occupancy_full.png ]]
cp -r "$plot_export/plots" "$output/charge_depth"
cp "$plot_export/inputs.json" "$output/charge_depth/inputs.json"
cp "$plot_export/selected/inputs.json" "$output/charge_depth/cohort.json"
cp "$plot_export/selected/"*.png "$plot_export/selected/"*.pdf "$output/charge_depth/"
printf '%s\n' "$plot_export" > "$output/charge_depth/scratch_export.txt"
if [[ -f $campaign/baseline_campaign.txt ]]; then
    cp "$campaign/"{baseline_campaign.txt,baseline_jobs.tsv} "$output/"
    cp "$campaign/jobs.tsv" "$output/fresh_jobs.tsv"
    awk 'FNR==1 && NR!=1 {next} {print}' "$campaign/baseline_jobs.tsv" "$campaign/jobs.tsv" > "$output/jobs.tsv"
else
    cp "$campaign/jobs.tsv" "$output/"
fi
cp "$snapshot/"{executable.sha256,scripts.sha256} "$output/"
if [[ -f $snapshot/build_info.txt ]]; then cp "$snapshot/build_info.txt" "$output/"; fi
touch "$output/completed"
echo "N=21 L=72 reweighting and charge-versus-depth results: $output"
