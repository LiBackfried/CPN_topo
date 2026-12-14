#!/bin/bash
# Test Slurm argument routing with a local mock instead of a real allocation.
set -euo pipefail
repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)
worker=N4_volume_benchmark/reweight_N4_common_betas_ubelix.sh
bash -n "$repo/$worker"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
project="$work/project"
mkdir -p "$work/bin" "$project/N4_volume_benchmark" "$project/N4_L90_res" "$project/N4_L120_res"
cp "$repo/$worker" "$repo/N4_volume_benchmark/n4_stream_expansion_plan.sh" "$project/N4_volume_benchmark/"
git -C "$project" init -q
git -C "$project" -c user.name=Test -c user.email=test@example.test commit --allow-empty -qm fixture
export NS_SCRATCH="$work/scratch" SLURM_SUBMIT_DIR="$project" SLURM_NTASKS=1 SLURM_CPUS_PER_TASK=1
export PATH="$work/bin:$PATH" MOCK_ARGS="$work/args"
printf '#!/bin/bash\ntrue\n' > "$work/bin/module"
printf '#!/bin/bash\ntrue\n' > "$work/bin/python"
printf '#!/bin/bash\nprintf "%%s\\n" "$@" > "$MOCK_ARGS"\n' > "$work/bin/srun"
chmod +x "$work/bin/"*
source "$project/N4_volume_benchmark/n4_stream_expansion_plan.sh"
for mode in 90 120-high 120-baseline; do
    case $mode in
        90) n4_72_stream_plan 90; ids=("${old_ids[@]}" 24881404 24881405 24881406 24881407); last=24881407 ;;
        120-high) n4_72_stream_plan 120; ids=("${old_ids[@]}" 24881411 24881414 24881417 24994626); last=24994626 ;;
        120-baseline) L=120; proposals=86400; total_count=24; depth=300000
            ids=(22885157 22904262 22904264 23350703 23350705 23350707); last=23350707 ;;
    esac
    base="$NS_SCRATCH/ns_N4_beta0p7_volume_benchmark/L$L"
    for id in "${ids[@]}"; do
        dir="$base/job_$id"
        mkdir -p "$dir"; touch "$dir/completed"
        printf '%s\n' "$L" > "$dir/lattice"
        printf '4\n' > "$dir/tasks"
    done
    job=$((1000+proposals))
    out="$project/N4_L${L}_res/common_betas${total_count}_p${proposals}_analysis_$job"
    SLURM_JOB_ID=$job bash "$project/$worker" "$mode"
    [[ -s "$out/completed" && -s "$out/git_revision.txt" ]]
    mapfile -t roots < <(grep -F "$base/job_" "$MOCK_ARGS")
    [[ ${#roots[@]} == "$((total_count/4))" && ${roots[-1]} == "$base/job_$last" ]]
    grep -Fxq -- '--preserve-run-order' "$MOCK_ARGS"
    grep -A1 -Fx -- '--expected-depth' "$MOCK_ARGS" | grep -Fxq "$depth"
    if [[ $mode == 120-high ]]; then
        ! grep -Eq 'job_(24881420|24994625|22885157)$' "$MOCK_ARGS"
    elif [[ $mode == 120-baseline ]]; then
        ! grep -q 'job_24994626$' "$MOCK_ARGS"
    fi
done
rm -- "$base/job_23350707/completed"
: > "$MOCK_ARGS"
if SLURM_JOB_ID=999 bash "$project/$worker" 120-baseline > "$work/incomplete.log" 2>&1; then exit 1; fi
[[ ! -s $MOCK_ARGS ]]
echo 'Passed all three reweighting routes, recovery leaf selection and incomplete-input rejection.'
