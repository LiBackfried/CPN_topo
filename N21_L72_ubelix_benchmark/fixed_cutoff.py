"""Prepare N=21 fixed-cutoff starts and summarize constrained charge mixing."""

import argparse
import csv
import json
from pathlib import Path
import shutil
import subprocess
import sys

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from analyze_mcmc import autocorrelation
from summarize import write_csv
from N4_volume_benchmark.scan_depth import common_prefix, load_ns_ensemble, target_statistics
from utils.cpn_io import discover_runs, read_config
from utils.mcmc import block_means
from utils.nest_sampl import combine_streams


def prepare(campaign, production):
    with (production / "jobs.tsv").open(newline="") as file:
        jobs = list(csv.DictReader(file, delimiter="\t"))
    roots = [Path(row["job_directory"]).resolve() for row in jobs]
    if (len(set(roots)) != 6 or len(roots) != 6 or
            any(row["updates"] != "5000" or row["proposals"] != "31000" or
                root.parent != production or root.name != f"job_{row['job_id']}" or
                not (root / "completed").is_file() for row, root in zip(jobs, roots))):
        raise ValueError("Expected the six completed L=72 production jobs")
    runs = discover_runs(roots)
    config, arrays = load_ns_ensemble(runs, cpn_n=21, source_beta=.60, cooling_step=25)
    expected = {"size": ["72", "72"], "num_live_pts": ["50"], "num_micro": ["4"],
                "num_single_site_stoc_upd": ["31000"], "num_MC_step": ["20000"],
                "meas_every": ["2048"], "num_norm": ["1"]}
    if (len(runs) != 24 or any(not (run / "completed").is_file() for run in runs) or
            any(len(rows) != 5001 for rows in arrays) or
            any(config.get(key) != value for key, value in expected.items())):
        raise ValueError("Expected the 24 complete long-prior L=72 streams")

    merged = combine_streams(common_prefix(arrays, 5000, 50))
    target, _ = target_statistics(merged, 72, .61, 21, .60)
    cutoffs = []
    for fraction in (.10, .50, .90):
        rank = int(np.searchsorted(target.log_z_curve, np.log(fraction)))
        cutoffs.append(dict(target_quantile=fraction, epsilon=float(merged.observables["action_density"][rank]),
                            minus_log_x=float(-merged.log_x[rank])))
    if not cutoffs[0]["epsilon"] > cutoffs[1]["epsilon"] > cutoffs[2]["epsilon"]:
        raise ValueError("Expected distinct, decreasing target quantile cutoffs")

    snapshot = campaign / "snapshot"
    candidates = []
    for run in runs:
        seed = int(read_config(run / "input.conf")["rng_seed"][0])
        for slot in (0, 25):
            path = run / f"conf.dat_live_{slot}"
            if not path.is_file():
                continue
            result = subprocess.run([str(snapshot / "cpn_ns_fixed_N21"), str(snapshot / "probe.input"),
                                     str(path)], capture_output=True, text=True, check=True)
            epsilon, q_u = map(float, result.stdout.split())
            if epsilon < cutoffs[-1]["epsilon"] - 1e-9:
                candidates.append(dict(source=str(path), source_seed=seed, epsilon=epsilon,
                                       q_u=q_u, sector=round(q_u)))
    selected = []
    for goal in (-4, 4, -1, 1):
        used = {row["source_seed"] for row in selected}
        choices = [row for row in candidates if row["source_seed"] not in used]
        if not choices:
            raise ValueError("Need four feasible saved configurations from different NS streams")
        selected.append(min(choices, key=lambda x: (abs(x["sector"] - goal), -x["epsilon"])))
    if not selected[0]["sector"] < 0 < selected[1]["sector"]:
        raise ValueError("Saved configurations did not supply both charge signs below every cutoff")

    output = campaign / "prepared"
    output.mkdir()
    for index, row in enumerate(selected):
        shutil.copyfile(row["source"], output / f"start_{index}.conf")
    (output / "cutoffs.txt").write_text("".join(f"{row['epsilon']:.17g}\n" for row in cutoffs))
    (output / "selection.json").write_text(json.dumps(
        dict(production=str(production), source_beta=.60, target_beta=.61, cooling_sweeps=25,
             cutoffs=cutoffs, starts=selected), indent=2, allow_nan=False) + "\n")
    (output / "completed").touch()


def analyze(campaign, output):
    preparation = campaign / "prepared"
    selection = json.loads((preparation / "selection.json").read_text())
    with (campaign / "jobs.tsv").open(newline="") as file:
        jobs = list(csv.DictReader(file, delimiter="\t"))
    pairs = {(int(row["cutoff"]), int(row["sweeps"])) for row in jobs}
    if (len(jobs) != 6 or len({row["job_id"] for row in jobs}) != 6 or
            pairs != {(cut, sweeps) for cut in range(3) for sweeps in (4, 8)}):
        raise ValueError("Expected all three cutoff jobs for both sweep counts")

    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt

    fig, axes = plt.subplots(3, 2, figsize=(11, 8), sharex=True, constrained_layout=True)
    diagnostics, sectors = [], []
    seeds = set()
    for job in jobs:
        cut, sweeps, job_id = (int(job[key]) for key in ("cutoff", "sweeps", "job_id"))
        limit = selection["cutoffs"][cut]["epsilon"]
        root = campaign / f"job_{job_id}"
        if not (root / "completed").is_file():
            raise ValueError(f"Incomplete simulation {root}")
        ax = axes[cut, (sweeps - 4) // 4]
        ax.set_title(f"ε < {limit:.6f} · {sweeps} overrelaxation sweeps")
        for index, start in enumerate(selection["starts"]):
            run = root / f"run_{index}"
            cfg = read_config(run / "input.conf")
            seed = int(cfg["rng_seed"][0])
            expected = {"num_ns_meas": ["8001"], "num_micro": [str(sweeps)],
                        "num_single_site_stoc_upd": ["31000"], "num_cool_step": ["25"]}
            if (seed in seeds or seed != 700000000 + 4 * job_id + index or
                    any(cfg.get(key) != val for key, val in expected.items())):
                raise ValueError(f"Unexpected chain settings in {run}")
            seeds.add(seed)
            values = np.loadtxt(run / "history.csv", delimiter=",", skiprows=1, ndmin=2)
            if (values.shape != (8001, 6) or not np.isfinite(values).all() or
                    not np.array_equal(values[:, 0], np.arange(8001)) or
                    np.any(values[:, 1] >= limit) or np.any(values[1:, 5] <= 0) or
                    np.any(np.abs(values[:, 2] - np.rint(values[:, 2])) > 1e-6) or
                    not np.allclose(values[0, 1:3], [start["epsilon"], start["q_u"]], rtol=0, atol=1e-9)):
                raise ValueError(f"Invalid history or initial configuration in {run}")
            ax.plot(values[:, 0], values[:, 2], linewidth=.45, alpha=.7, label=f"start {index+1}")
            for burn in (500, 2000):
                retained = values[burn+1:]
                keys = dict(cutoff=cut, epsilon_cutoff=limit, sweeps=sweeps, job_id=job_id,
                            start=index, seed=seed, source_seed=start["source_seed"], burn_blocks=burn)
                q_int = np.rint(retained[:, 2]).astype(int)
                charge = q_int.astype(float)
                mean_time = float(retained[:, 5].mean())
                for q, count in zip(*np.unique(q_int, return_counts=True)):
                    sectors.append(dict(**keys, charge=int(q), count=int(count),
                                        fraction=float(count / len(q_int))))
                for observable, series in (("epsilon", retained[:, 1]), ("Q_U", charge), ("Q_U_squared", charge**2)):
                    acf = autocorrelation(series, stride=1, lag_power=8)
                    tau = acf.pop("tau_int_cycles")
                    window = acf.pop("window_cycles")
                    short = block_means(series, 128)
                    long = block_means(series, 512)
                    diagnostics.append(dict(**keys, observable=observable, mean=float(series.mean()),
                        blocked_se_128=float(short.std(ddof=1) / np.sqrt(len(short))),
                        blocked_se_512=float(long.std(ddof=1) / np.sqrt(len(long))),
                        sector_transitions=int(np.count_nonzero(np.diff(q_int))),
                        kernel_s_per_block=mean_time, tau_int_blocks=tau, window_blocks=window,
                        two_tau_kernel_s=None if tau is None else 2*tau*mean_time, **acf))
    for ax in axes.flat:
        ax.axvline(2000, color="black", linestyle="--", linewidth=.7)
        ax.set_ylabel(r"$Q_U$")
    axes[0, 0].legend(fontsize=7, ncol=2)
    fig.supxlabel("Constrained update block")
    fig.suptitle("N=21, L=72 fixed-cutoff charge histories at 25 cooling sweeps")
    output.mkdir()
    fig.savefig(output / "charge_histories.png", dpi=160)
    plt.close(fig)
    write_csv(output / "diagnostics.csv", diagnostics)
    write_csv(output / "charge_sectors.csv", sectors)
    shutil.copyfile(preparation / "selection.json", output / "selection.json")
    shutil.copyfile(campaign / "jobs.tsv", output / "jobs.tsv")
    for name in ("sources.sha256", "build_info.txt"):
        source = campaign / "snapshot" / name
        if source.is_file():
            shutil.copyfile(source, output / name)
    (output / "completed").touch()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mode", choices=("prepare", "analyze"))
    parser.add_argument("campaign", type=Path)
    parser.add_argument("path", type=Path, help="Production scratch directory or analysis destination")
    args = parser.parse_args()
    try:
        action = prepare if args.mode == "prepare" else analyze
        action(args.campaign.resolve(), args.path.resolve())
    except subprocess.CalledProcessError as exc:
        parser.error(f"Configuration inspection failed: {exc.stderr.strip()}")
    except (OSError, ValueError, KeyError) as exc:
        parser.error(str(exc))


if __name__ == "__main__":
    main()
