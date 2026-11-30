import csv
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
            folder = high_root / "proposal_comparison"
            folder.mkdir(parents=True)
            (high_root / "completed").touch()
            (folder / "inputs.json").write_text("{}")
            source = folder / "observables.csv"
            source.write_text("subset,streams,observable,estimate,bootstrap_se,mcmc_mean,mcmc_se\n"
                              "baseline24,24,xi_L_squared,81,9,99,3\n"
                              "control24,24,xi_L_squared,100,8,99,3\n")
            points = [dict(method="NS", L=120, beta=.95, xi_L_squared=64., xi_L_squared_se=5., input_file="baseline"),
                      dict(method="NS", L=120, beta=1., xi_L_squared=81., xi_L_squared_se=9., input_file="baseline"),
                      dict(method="MCMC", L=120, beta=1., xi_L_squared=98., xi_L_squared_se=2., input_file="old_mc")]
            paths = []
            with patch.multiple(sources, REPO=root, HIGH_ROOT=high_root):
                sources.add_high_proposal_point(points, paths, ("xi_L_squared",))
            self.assertEqual(len(points), 4)
            baseline = [p for p in points if p["method"] == "NS" and not sources.is_high(p)]
            high, = [p for p in points if sources.is_high(p)]
            self.assertEqual([(p["beta"], p["xi_L_squared"]) for p in baseline], [(.95, 64.), (1., 81.)])
            self.assertEqual((high["beta"], high["xi_L_squared"], high["xi_L_squared_se"]), (1., 100., 8.))
            self.assertEqual((high["streams"], high["stochastic_proposals"]), (24, 172800))
            self.assertTrue(all(p["stochastic_proposals"] == 86400 for p in baseline))
            mc, = [p for p in points if p["method"] == "MCMC"]
            self.assertEqual((mc["xi_L_squared"], mc["xi_L_squared_se"], mc["mcmc_block_size"]), (99., 3., 512))
            self.assertIn(source, paths)

    def test_incomplete_new_analysis_is_not_used(self):
        with TemporaryDirectory() as tmp:
            root = Path(tmp)
            points = [dict(method="NS", L=90, beta=.95, input_file="old")]
            with patch.object(sources, "HIGH_ROOT", root):
                sources.add_high_proposal_point(points, [], ("xi_L_squared",))
            self.assertEqual(len(points), 1)
            self.assertEqual(points[0]["streams"], 12)
            self.assertEqual(points[0]["stochastic_proposals"], 48600)


if __name__ == "__main__":
    unittest.main()
