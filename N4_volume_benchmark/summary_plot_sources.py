"""Explicit cohort selection for the current N=4 summary figures."""

import csv
import json
import math
from pathlib import Path

REPO = Path(__file__).resolve().parents[1]
OUTPUT = REPO / "N4_volume_benchmark/summary_figures_20261211"
UPDATED_ANALYSES = {
    66: "N4_L66_res/streams56_p26136_analysis_24732555",
    90: "N4_L90_res/streams56_p48600_analysis_24732559",
    120: "N4_L120_res/streams56_p172800_analysis_24732569",
}
HIGH_ROOT = REPO / UPDATED_ANALYSES[120]
HIGH_COHORT = "L120_172800"
BASELINE_STREAMS = {22: 100, 38: 24, 66: 12, 90: 12, 120: 24}
BASELINE_PROPOSALS = {22: 1500, 38: 8664, 66: 26136, 90: 48600, 120: 86400}
DEPTHS = {22: 50000, 38: 35000, 66: 110000, 90: 210000, 120: 300000}


def is_high(point):
    return point.get("cohort") == HIGH_COHORT


def save_figure(fig, output, stem, dpi=240):
    for extension in ("png", "pdf", "svg"):
        path = output / f"{stem}.{extension}"
        fig.savefig(path, dpi=dpi)
        if extension == "svg":
            path.write_text("\n".join(line.rstrip() for line in path.read_text(encoding="utf-8").splitlines()) + "\n",
                            encoding="utf-8", newline="\n")


def completed_analysis(lattice, repo=None):
    """Return the pinned, completed expansion; partial copies never replace data."""
    base = REPO if repo is None else repo
    root = HIGH_ROOT if lattice == 120 and repo is None else base / UPDATED_ANALYSES.get(lattice, "__absent__")
    return root if (root / "completed").is_file() else None


def analysis_metadata(root, lattice):
    meta = json.loads((root / "inputs.json").read_text(encoding="utf-8"))
    expected_proposals = 172800 if lattice == 120 else BASELINE_PROPOSALS[lattice]
    if (meta["L"], meta["cpn_n"], meta["source_beta"], meta["theta"], meta["proposals"], meta["updates"]) != (
            lattice, 4, .7, 0, expected_proposals, DEPTHS[lattice]):
        raise ValueError(f"Incompatible expanded analysis: {root}")
    return meta


def add_high_proposal_point(points, paths, quantities):
    """Replace L66/L90 with expanded samples; add L120's distinct proposal cohort."""
    for point in points:
        ns = point["method"] == "NS"
        point.update(cohort="baseline" if ns else "MCMC",
                     streams=BASELINE_STREAMS[point["L"]] if ns else 3,
                     stochastic_proposals=BASELINE_PROPOSALS[point["L"]] if ns else "",
                     mcmc_block_size="" if ns else 128)
        point.setdefault("updates", DEPTHS[point["L"]] if ns else "")
    for lattice in UPDATED_ANALYSES:
        root = completed_analysis(lattice)
        if root is None:
            continue
        meta = analysis_metadata(root, lattice)
        source = root / "observables.csv"
        with source.open(encoding="utf-8", newline="") as handle:
            rows = [r for r in csv.DictReader(handle) if r["subset"] == f"full{meta['NS_streams']}"
                    and r["observable"] in quantities]
        expected = {(float(beta), key) for beta in meta["targets"] for key in quantities}
        keys = [(float(r["beta"]), r["observable"]) for r in rows]
        if len(keys) != len(expected) or set(keys) != expected or any(int(r["streams"]) != meta["NS_streams"] for r in rows):
            raise ValueError(f"Missing or duplicate full-ensemble statistics: {source}")
        indexed = dict(zip(keys, rows))
        template = next(p for p in points if p["method"] == "NS" and p["L"] == lattice)
        updated = []
        for beta in meta["targets"]:
            point = dict(template)
            point.update(beta=beta, cohort=HIGH_COHORT if lattice == 120 else "baseline",
                         streams=meta["NS_streams"], stochastic_proposals=meta["proposals"],
                         updates=meta["updates"], input_file=str(source.relative_to(REPO)))
            for key in quantities:
                row = indexed[float(beta), key]
                value, error = float(row["estimate"]), float(row["bootstrap_se"])
                if not math.isfinite(value) or not math.isfinite(error) or error < 0:
                    raise ValueError(f"Invalid canonical statistic: {source}")
                point[key], point[f"{key}_se"] = value, error
            updated.append(point)
        if lattice != 120:
            points[:] = [p for p in points if not (p["method"] == "NS" and p["L"] == lattice)]
        points.extend(updated)
        mc = next(p for p in points if p["method"] == "MCMC" and p["L"] == lattice)
        for key in quantities:
            row = indexed[float(meta["MCMC_beta"]), key]
            value, error = float(row["mcmc_mean"]), float(row["mcmc_se"])
            if not math.isfinite(value) or not math.isfinite(error) or error < 0:
                raise ValueError(f"Invalid MCMC reference: {source}")
            mc[key], mc[f"{key}_se"] = value, error
        mc.update(input_file=str(source.relative_to(REPO)), mcmc_block_size=meta["block_size_measurements"])
        paths.extend([source, root / "inputs.json"])
