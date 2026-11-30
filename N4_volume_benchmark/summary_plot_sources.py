"""Explicit cohort metadata for the current N=4 summary figures."""

import csv
from pathlib import Path


REPO = Path(__file__).resolve().parents[1]
OUTPUT = REPO / "N4_volume_benchmark/summary_figures_20261130"
HIGH_ROOT = REPO / "N4_L120_res/proposals172800_24streams_analysis_23615831"
HIGH_COHORT = "L120_172800"
BASELINE_STREAMS = {22: 100, 38: 24, 66: 12, 90: 12, 120: 24}
BASELINE_PROPOSALS = {22: 1500, 38: 8664, 66: 26136, 90: 48600, 120: 86400}
DEPTHS = {22: 50000, 38: 35000, 66: 110000, 90: 210000, 120: 300000}


def is_high(point):
    return point.get("cohort") == HIGH_COHORT


def add_high_proposal_point(points, paths, quantities):
    """Add a separately marked beta=1 control; never pool it with the baseline."""
    for point in points:
        ns = point["method"] == "NS"
        point.update(cohort="baseline" if ns else "MCMC",
                     streams=BASELINE_STREAMS[point["L"]] if ns else 3,
                     stochastic_proposals=BASELINE_PROPOSALS[point["L"]] if ns else "",
                     mcmc_block_size="" if ns else 128)
        point.setdefault("updates", DEPTHS[point["L"]] if ns else "")
    source = HIGH_ROOT / "proposal_comparison/observables.csv"
    if not (HIGH_ROOT / "completed").is_file() or not source.is_file():
        return
    with source.open(encoding="utf-8", newline="") as handle:
        rows = {row["observable"]: row for row in csv.DictReader(handle) if row["subset"] == "control24"}
    if any(key not in rows for key in quantities) or any(int(rows[key]["streams"]) != 24 for key in quantities):
        raise ValueError("Missing 24-stream high-proposal canonical statistics")
    template = next(p for p in points if p["method"] == "NS" and p["L"] == 120 and p["beta"] == 1.)
    high = dict(template)
    high.update(cohort=HIGH_COHORT, streams=24, stochastic_proposals=172800,
                input_file=str(source.relative_to(REPO)), updates=300000)
    mc = next(p for p in points if p["method"] == "MCMC" and p["L"] == 120)
    for key in quantities:
        high[key], high[f"{key}_se"] = float(rows[key]["estimate"]), float(rows[key]["bootstrap_se"])
        mc[key], mc[f"{key}_se"] = float(rows[key]["mcmc_mean"]), float(rows[key]["mcmc_se"])
    mc.update(input_file=str(source.relative_to(REPO)), mcmc_block_size=512)
    points.append(high)
    paths.extend([source, HIGH_ROOT / "proposal_comparison/inputs.json"])
