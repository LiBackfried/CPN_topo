"""Check the four L=150 leaves and write cumulative reweighting diagnostics."""

import argparse
from pathlib import Path
import shutil
from statistics import median
import sys
from types import SimpleNamespace

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from N4_volume_benchmark.scan_depth import STATISTICS, TOPOLOGY_STATISTICS, load_ns_ensemble, scan
from N21_L72_ubelix_benchmark.summarize import metric, write_csv
from utils.cpn_io import read_config


TARGETS = (.60, .61, .62, .64, .66, .68, .70, .71, .72, .73, .74, .75)


def analyze(job, output):
    runs = [job / f"run_{index}" for index in range(4)]
    if not (job / "completed").is_file() or any(not (r / "completed").is_file() for r in runs):
        raise ValueError(f"Expected a completed four-stream simulation in {job}")
    total = int((job / "total_updates.txt").read_text())
    segment = int((job / "segment_updates.txt").read_text())
    config, chains = load_ns_ensemble(runs, cpn_n=21, source_beta=.60, cooling_step=25)
    expected = {"size": ["150", "150"], "num_live_pts": ["50"], "num_micro": ["4"],
                "num_single_site_stoc_upd": ["67500"], "num_MC_step": ["20000"],
                "meas_every": ["4096"], "num_norm": ["1"]}
    if (not 0 < segment <= total or any(config.get(k) != v for k, v in expected.items())
            or any(len(chain) != total+1 for chain in chains)):
        raise ValueError("Unexpected L150 stage configuration or cumulative history")

    timings, initial = [], []
    depths = None
    for run in runs:
        settings = read_config(run / "input.conf")
        seed = int(settings["rng_seed"][0])
        if int(settings["num_ns_meas"][0]) != segment+1:
            raise ValueError(f"Unexpected segment length: {run}")
        stdout = (run / "stdout.log").read_text()
        process = dict(line.split("=", 1) for line in (run / "timing.txt").read_text().splitlines())
        node, model = (run / "node.txt").read_text().splitlines()
        loop = metric(stdout, "#NS loop wall time:")
        timings.append(dict(stream=run.name, seed=seed, node=node, cpu_model=model, updates=segment,
                            initialization_wall_s=metric(stdout, "#Heatbath init wall time:"),
                            loop_wall_s=loop, loop_wall_s_per_update=loop/segment,
                            process_wall_s=float(process["elapsed_seconds"]),
                            max_rss_kib=int(process["max_rss_kib"])))
        # load_ns_ensemble already validated the chain, including cycles and repeated boundaries.
        first = run
        history_depths = [total]
        while (first / "parent_run").is_file():
            first = (first / (first / "parent_run").read_text().strip()).resolve()
            if first.parent.parent != job.parent or not (first / "completed").is_file():
                raise ValueError(f"Expected a completed parent stream in the same campaign: {first}")
            depth = int((first.parent / "total_updates.txt").read_text())
            if not 0 < depth < history_depths[-1]:
                raise ValueError(f"Invalid parent stage depth: {first}")
            history_depths.append(depth)
        if depths is None:
            depths = history_depths
        elif depths != history_depths:
            raise ValueError("The four streams must use the same stage depths")
        live = np.loadtxt(first / "initial_live.csv", delimiter=",", skiprows=1, ndmin=2)
        if (live.shape != (50, 3) or not np.isfinite(live).all()
                or not np.array_equal(live[:, 0], np.arange(50))):
            raise ValueError(f"Unexpected initial live-point measurements: {first}")
        charge = live[:, 2]
        initial.append(dict(stream=run.name, seed=seed, live_points=50, cooling_steps=25,
                            mean_action_density=float(live[:, 1].mean()), mean_Q_U=float(charge.mean()),
                            mean_Q_U_squared=float((charge**2).mean()),
                            min_charge=float(charge.min()), max_charge=float(charge.max())))

    # A short pilot can time successfully before all four streams share an energy interval.
    highest_common_start = min(chain[0, 0] for chain in chains)
    covered = [depth for depth in depths if max(chain[depth, 0] for chain in chains) < highest_common_start]
    rows = []
    if covered:
        last_covered = max(covered)
        options = SimpleNamespace(updates=covered, targets=TARGETS, bootstrap=200, seed=20261207)
        rows = scan([chain[:last_covered+1] for chain in chains], 150, 50, options,
                    cpn_n=21, source_beta=.60, keys=STATISTICS + TOPOLOGY_STATISTICS)
    output.mkdir()
    if rows:
        write_csv(output / "depth.csv", rows)
    write_csv(output / "timing.csv", timings)
    write_csv(output / "initial_live_summary.csv", initial)
    shutil.copyfile(job.parent / "snapshot/sources.sha256", output / "sources.sha256")
    report = [
        "# N=21 L=150 source β=0.60 stage", "",
        f"Simulation {job.name} contributed {segment:,} updates to each of four streams.",
        f"Cumulative depth is {total:,} updates per stream.", "",
        f"Median initialization wall time was {median(r['initialization_wall_s'] for r in timings):.1f} s.",
        f"Median loop wall time was {median(r['loop_wall_s_per_update'] for r in timings):.4f} s/update.",
        f"Longest measured process wall time was {max(r['process_wall_s'] for r in timings):.1f} s.", "",
    ]
    missing = sorted(set(depths) - set(covered))
    if missing:
        report.extend(["The four streams lack common energy support at these cumulative depths: "
                       + ", ".join(f"{depth:,}" for depth in missing) + ".", ""])
    if rows:
        report.extend([f"Reweighting diagnostics at {last_covered:,} updates per stream.", "",
                       "| Target β | Weight in final tenth | Stream weight ESS | Largest stream weight |",
                       "| ---: | ---: | ---: | ---: |"])
        for row in rows:
            if row["updates"] == last_covered:
                report.append(f"| {row['target_beta']:.2f} | {row['last_tenth_target_mass']:.3%} | "
                              f"{row['stream_weight_ess']:.2f} | {row['max_stream_weight']:.2%} |")
        report.extend(["", "The depth table includes paired whole-stream bootstrap shifts. "
                       "The four-stream errors are exploratory."])
    report.extend(["", "Timing covers this segment. For continuations, initialization is checkpoint loading."])
    (output / "REPORT.md").write_text("\n".join(report) + "\n", encoding="utf-8")
    (output / "completed").touch()
    print(f"L150 stage analysis at {total:,} updates per stream: {output}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("simulation", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    try:
        analyze(args.simulation.resolve(), args.output.resolve())
    except (OSError, ValueError, KeyError) as exc:
        parser.error(str(exc))
