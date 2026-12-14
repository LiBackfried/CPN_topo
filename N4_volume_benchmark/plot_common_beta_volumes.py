#!/usr/bin/env python3
"""Compare the saved CP^3 volumes at the same target beta."""

import argparse
import csv
import hashlib
import json
import re
import sys
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

if not __package__:
    sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from N4_volume_benchmark.plot_beta_weights import BETAS
from N4_volume_benchmark.plot_energy_summary import load_energy_points
from N4_volume_benchmark.plot_physics_summary import LARGE, LATTICES, REPO, load_points, read_csv
from N4_volume_benchmark.summary_plot_sources import HIGH_COHORT, UPDATED_ANALYSES, save_figure


PRIMARY = tuple((L, HIGH_COHORT if L == 120 else "baseline") for L in LATTICES)
BASELINE = (120, "baseline")
SCANS = {(90, 48600): ("baseline", 72, 210000),
         (120, 172800): (HIGH_COHORT, 72, 300000),
         (120, 86400): ("baseline", 24, 300000)}
KEYS = ("xi_L_squared", "chi_topological", "mean_action_density")
PANELS = (("xi_L_squared", r"$\xi_L^2$", 1), ("xi_L_over_L", r"$\xi_L/L$", 1),
          ("mean_action_density", r"Action density $\langle\epsilon\rangle$", 1),
          ("chi_topological", r"$10^4\,\chi_t$", 1e4))


def identity(point):
    return tuple(point[k] for k in ("method", "L", "cohort", "beta"))


def run_identity(path):
    match = re.search(r"/job_(\d+)/run_?(\d+)$", path.replace("\\", "/"))
    if match is None:
        raise ValueError(f"Unrecognized saved run path: {path}")
    return tuple(map(int, match.groups()))


def read_reweighting(directory):
    if not (directory / "completed").is_file():
        raise ValueError(f"Missing reweighting completion marker: {directory}")
    provenance = directory / "inputs.json"
    meta = json.loads(provenance.read_text(encoding="utf-8"))
    cfg = meta["config"]
    L, second = map(int, cfg["size"])
    proposals = int(cfg["num_single_site_stoc_upd"][0])
    if (L, proposals) not in SCANS:
        raise ValueError(f"Unexpected cohort: {directory}")
    cohort, streams, depth = SCANS[L, proposals]
    if (L != second or meta["depth"] != depth or meta["available_chains"] != streams
            or len(meta["runs"]) != streams or tuple(meta["betas"]) != BETAS
            or (float(cfg["beta"][0]), float(cfg["theta"][0]), int(cfg["num_live_pts"][0])) != (.7, 0, 50)):
        raise ValueError(f"Unexpected grid, parameters or stream count: {directory}")

    if (L, cohort) == BASELINE:
        anchor = LARGE[L][0] / "inputs.tsv"
        with anchor.open(encoding="utf-8", newline="") as handle:
            jobs = [int(row["job_id"]) for row in csv.DictReader(handle, delimiter="\t") if row["kind"] == "ns"]
        expected_runs = [(job, run) for job in jobs for run in range(4)]
    else:
        anchor = REPO / UPDATED_ANALYSES[L] / "inputs.json"
        expected_runs = [run_identity(path) for path in json.loads(anchor.read_text(encoding="utf-8"))["NS_paths"]]
    if [run_identity(path) for path in meta["runs"]] != expected_runs:
        raise ValueError(f"Stream leaves or run order differ from {anchor}: {directory}")

    scan = directory / "beta_scan.csv"
    rows = read_csv(scan)
    if len(rows) != len(BETAS) or {float(row["target_beta"]) for row in rows} != set(BETAS):
        raise ValueError(f"Expected the full seven-beta grid: {scan}")
    points = []
    for row in rows:
        if tuple(int(row[k]) for k in ("L", "chains", "updates", "stochastic_proposals")) != (L, streams, depth, proposals):
            raise ValueError(f"Inconsistent scan row: {scan}")
        point = dict(method="NS", L=L, V=L**2, cohort=cohort, beta=float(row["target_beta"]),
                     streams=streams, stochastic_proposals=proposals, updates=depth,
                     physics_source=str(scan), energy_source=str(scan))
        for k in KEYS:
            point[k] = float(row[k])
            point[f"{k}_se"] = float(row[f"{k}_bootstrap_se"])
        points.append(point)
    return (L, cohort), points, [scan, provenance, anchor]


def compare(reweighted=()):
    physics, paths = load_points()
    energy, energy_paths = load_energy_points()
    indexed_energy = {identity(p): p for p in energy}
    fields = ("method", "L", "V", "cohort", "beta", "streams", "stochastic_proposals", "updates")
    points = {}
    for row in physics:
        k = identity(row)
        en = indexed_energy[k]
        point = {key: row[key] for key in fields}
        point.update(physics_source=row["input_file"], energy_source=en["input_file"])
        for observable in KEYS:
            source = en if observable == "mean_action_density" else row
            point[observable], point[f"{observable}_se"] = source[observable], source[f"{observable}_se"]
        points[k] = point
    paths.extend(energy_paths)

    seen = set()
    for directory in reweighted:
        ensemble, updated, inputs = read_reweighting(directory)
        if ensemble in seen:
            raise ValueError(f"Multiple reweighting analyses for the same cohort: {directory}")
        seen.add(ensemble)
        paths.extend(inputs)
        for point in updated:
            k = identity(point)
            if k in points and any(not np.isclose(point[name], points[k][name], rtol=1e-9, atol=1e-10) for name in KEYS):
                raise ValueError(f"Reweighting disagrees with the saved value at {k}: {directory}")
            points[k] = point

    for point in points.values():
        for k in KEYS:
            if not np.isfinite([point[k], point[f"{k}_se"]]).all() or point[f"{k}_se"] < 0:
                raise ValueError(f"Invalid estimate or error: {point}")
        xi2 = point["xi_L_squared"]
        resolved = xi2 > point["xi_L_squared_se"]
        point["xi_L_over_L"] = np.sqrt(xi2) / point["L"] if resolved else np.nan
        point["xi_L_over_L_se"] = point["xi_L_squared_se"] / (2 * point["L"] * np.sqrt(xi2)) if resolved else np.nan
    betas = [beta for beta in BETAS if all(("NS", *key, beta) in points for key in PRIMARY)]
    if not betas:
        raise ValueError("No beta has NS data for all five primary volumes")
    coverage = []
    for beta in BETAS:
        for L, cohort in (*PRIMARY, BASELINE):
            p = points.get(("NS", L, cohort, beta))
            coverage.append(dict(beta=beta, L=L, cohort=cohort, available=p is not None,
                                 xi_ratio_resolved=bool(p and np.isfinite(p["xi_L_over_L"]))))
    return list(points.values()), betas, coverage, paths


def plot_beta(points, beta, output):
    at_beta = [p for p in points if p["beta"] == beta]
    fig, axes = plt.subplots(2, 2, figsize=(10.4, 6.7), layout="constrained")
    v = [L**2 for L in LATTICES]
    for ax, (key, label, scale) in zip(axes.flat, PANELS):
        primary = [next(p for p in at_beta if identity(p) == ("NS", *c, beta)) for c in PRIMARY]
        mcmc = sorted((p for p in at_beta if p["method"] == "MCMC"), key=lambda p: p["L"])
        baseline = [p for p in at_beta if identity(p) == ("NS", *BASELINE, beta)]
        for rows, name, color, style in ((primary, "NS volume series", "#2369a4", "o-"),
                                         (mcmc, "Direct MCMC", "#b66019", "D"),
                                         (baseline, "L120, 86,400 proposals", "#228475", "s")):
            if rows:
                ax.errorbar([p["V"] for p in rows], [scale*p[key] for p in rows],
                            yerr=[scale*p[f"{key}_se"] for p in rows], fmt=style, color=color,
                            markerfacecolor="none", capsize=3, label=name)
        ax.set(xscale="log", xlabel=r"Volume $V=L^2$", ylabel=label)
        ax.set_xticks(v, [rf"${L}^2$" for L in LATTICES])
        ax.grid(alpha=.22)
        if key == "xi_L_over_L" and (missing := [str(p["L"]) for p in primary if not np.isfinite(p[key])]):
            ax.text(.025, .95, "Unresolved at L=" + ", ".join(missing), transform=ax.transAxes, va="top", fontsize=9)
    axes[0, 0].legend(loc="best", fontsize=9)
    fig.suptitle(rf"CP$^3$ at fixed target coupling $\beta={beta:.2f}$")
    fig.supxlabel(r"NS source $\beta_0=0.70$, $\theta=0$. L120 on the volume series uses 172,800 proposals. Error bars are one SE.", fontsize=9)
    save_figure(fig, output, f"volume_beta{beta:.2f}".replace(".", "p"))
    plt.close(fig)


def write_comparison(output, reweighted=()):
    points, betas, coverage, paths = compare(reweighted)
    output.mkdir(parents=True, exist_ok=False)
    for file, rows in (("points.csv", points), ("beta_coverage.csv", coverage)):
        with (output / file).open("w", newline="", encoding="utf-8") as handle:
            writer = csv.DictWriter(handle, fieldnames=list(rows[0]))
            writer.writeheader()
            writer.writerows(rows)
    (output / "provenance.json").write_text(json.dumps({
        "plotted_betas": betas,
        "sources": [{"path": str(path), "sha256": hashlib.sha256(path.read_bytes()).hexdigest()}
                    for path in dict.fromkeys(paths)],
        "reference": "Direct MCMC only at its simulated beta; Table III excluded",
        "xi_L_over_L": "Propagated from xi squared; omitted if xi squared minus SE is nonpositive",
    }, indent=2) + "\n", encoding="utf-8")
    for beta in betas:
        plot_beta(points, beta, output)
    print(f"Saved common-beta figures at {', '.join(f'{beta:.2f}' for beta in betas)} to {output}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--reweighted", type=Path, nargs="*", default=[], help="Completed common-beta job directories")
    args = parser.parse_args()
    try:
        write_comparison(args.output, args.reweighted)
    except (OSError, ValueError, KeyError) as exc:
        parser.error(str(exc))
