import csv
import json
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

from N4_volume_benchmark import summary_plot_sources as sources


class UpdatedSummarySourceTests(unittest.TestCase):
    def test_high_proposal_cohort_stays_separate_and_mc_uses_matching_errors(self):
        with TemporaryDirectory() as tmp:
            root = Path(tmp)
            high_root = root / "new_analysis"
            folder = high_root
            folder.mkdir(parents=True)
            (high_root / "completed").touch()
            (folder / "inputs.json").write_text(json.dumps(dict(
                L=120, cpn_n=4, source_beta=.7, theta=0, proposals=172800, updates=300000,
                NS_streams=32, targets=[.9, .95, 1.], MCMC_beta=1., block_size_measurements=512)))
            source = folder / "observables.csv"
            source.write_text("subset,streams,beta,observable,estimate,bootstrap_se,mcmc_mean,mcmc_se\n"
                              "old24,24,1.0,xi_L_squared,81,9,99,3\n"
                              "full32,32,0.9,xi_L_squared,21,5,,\n"
                              "full32,32,0.95,xi_L_squared,56,6,,\n"
                              "full32,32,1.0,xi_L_squared,100,8,99,3\n")
            points = [dict(method="NS", L=120, beta=.95, xi_L_squared=64., xi_L_squared_se=5., input_file="baseline"),
                      dict(method="NS", L=120, beta=1., xi_L_squared=81., xi_L_squared_se=9., input_file="baseline"),
                      dict(method="MCMC", L=120, beta=1., xi_L_squared=98., xi_L_squared_se=2., input_file="old_mc")]
            paths = []
            with patch.multiple(sources, REPO=root, HIGH_ROOT=high_root):
                sources.add_high_proposal_point(points, paths, ("xi_L_squared",))
            self.assertEqual(len(points), 6)
            baseline = [p for p in points if p["method"] == "NS" and not sources.is_high(p)]
            high_points = [p for p in points if sources.is_high(p)]
            high, = [p for p in high_points if p["beta"] == 1.]
            self.assertEqual([p["beta"] for p in high_points], [.9, .95, 1.])
            self.assertEqual([(p["beta"], p["xi_L_squared"]) for p in baseline], [(.95, 64.), (1., 81.)])
            self.assertEqual((high["beta"], high["xi_L_squared"], high["xi_L_squared_se"]), (1., 100., 8.))
            self.assertEqual((high["streams"], high["stochastic_proposals"]), (32, 172800))
            self.assertTrue(all(p["stochastic_proposals"] == 86400 for p in baseline))
            mc, = [p for p in points if p["method"] == "MCMC"]
            self.assertEqual((mc["xi_L_squared"], mc["xi_L_squared_se"], mc["mcmc_block_size"]), (99., 3., 512))
            self.assertIn(source, paths)
            # Partial target coverage must never silently retain stale values.
            source.write_text(source.read_text().replace("full32,32,0.95,xi_L_squared,56,6,,\n", ""))
            with patch.multiple(sources, REPO=root, HIGH_ROOT=high_root):
                with self.assertRaisesRegex(ValueError, "Missing or duplicate"):
                    sources.add_high_proposal_point(points[:3], [], ("xi_L_squared",))

    def test_expanded_same_proposal_ensemble_replaces_old_sample(self):
        with TemporaryDirectory() as tmp:
            root = Path(tmp)
            folder = root / sources.UPDATED_ANALYSES[90]
            folder.mkdir(parents=True)
            (folder / "completed").touch()
            (folder / "inputs.json").write_text(json.dumps(dict(
                L=90, cpn_n=4, source_beta=.7, theta=0, proposals=48600, updates=210000,
                NS_streams=32, targets=[.95], MCMC_beta=.95, block_size_measurements=512)))
            (folder / "observables.csv").write_text(
                "subset,streams,beta,observable,estimate,bootstrap_se,mcmc_mean,mcmc_se\n"
                "old24,24,0.95,xi_L_squared,53,4,55,2\n"
                "full32,32,0.95,xi_L_squared,49,3.5,55,2\n")
            points = [dict(method="NS", L=90, beta=.95, xi_L_squared=60),
                      dict(method="MCMC", L=90, beta=.95, xi_L_squared=55)]
            with patch.multiple(sources, REPO=root, HIGH_ROOT=root / "absent"):
                sources.add_high_proposal_point(points, [], ("xi_L_squared",))
            ns, = [p for p in points if p["method"] == "NS"]
            self.assertEqual((ns["xi_L_squared"], ns["streams"], ns["cohort"]), (49, 32, "baseline"))

    def test_incomplete_new_analysis_is_not_used(self):
        with TemporaryDirectory() as tmp:
            root = Path(tmp)
            points = [dict(method="NS", L=90, beta=.95, input_file="old")]
            with patch.multiple(sources, REPO=root, HIGH_ROOT=root):
                sources.add_high_proposal_point(points, [], ("xi_L_squared",))
            self.assertEqual(len(points), 1)
            self.assertEqual(points[0]["streams"], 12)
            self.assertEqual(points[0]["stochastic_proposals"], 48600)


if __name__ == "__main__":
    unittest.main()
