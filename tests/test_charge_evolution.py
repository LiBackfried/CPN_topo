import json
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

import numpy as np

from N4_volume_benchmark import plot_L120_charge_evolution as evolution
from test_charge_moments import make_ns


class ChargeEvolutionTests(unittest.TestCase):
    def test_export_uses_global_live_count_and_keeps_charge_definitions_aligned(self):
        with TemporaryDirectory() as tmp:
            root=Path(tmp); paths=make_ns(root/'raw')
            info=evolution.export_cohort(paths,root/'export',22,1500,40,.7001,7,9,5)
            with np.load(root/'export/charge_evolution.npz') as data:
                self.assertEqual(info['n_live_effective'],100)
                self.assertEqual(info['trace_points'],7)
                self.assertEqual(info['grid_points'],10)
                np.testing.assert_allclose(data['trace_x'],(data['trace_rank']+1)/100)
                np.testing.assert_allclose(data['source_mass'].sum(),1)
                np.testing.assert_allclose(data['target_mass'].sum(),1)
                for name,_ in evolution.CHARGES:
                    self.assertEqual(data['counts_'+name].sum(),info['retained_points'])
                for epsilon,owner,charges in zip(data['trace_epsilon'],data['trace_owner'],data['trace_q']):
                    seed=int(owner)+1
                    step=int(round((.8+seed*.0001-epsilon)*40/.3))
                    np.testing.assert_allclose(charges,[(step+seed)%3-1,.3*step,-.2*step])
                low,high=info['target_window_x']
                self.assertGreaterEqual(data['zoom_x'].min(),low)
                self.assertLessEqual(data['zoom_x'].max(),high)
            with self.assertRaisesRegex(ValueError,'overwrite'):
                evolution.export_cohort(paths,root/'export',22,1500,40)

    def test_all_point_occupancy_preserves_rare_state_omitted_by_scatter_thinning(self):
        with TemporaryDirectory() as tmp:
            root=Path(tmp); paths=make_ns(root/'raw')
            path=paths[0]/'topo.dat'
            topology=np.loadtxt(path)
            topology[(topology[:,0]==17)&(topology[:,1]==50),2]=50.25
            np.savetxt(path,topology)
            info=evolution.export_cohort(paths,root/'export',22,1500,40,.7001,2,8,2)
            with np.load(root/'export/charge_evolution.npz') as data:
                self.assertNotIn(50.25,data['trace_q'][:,0])
                index=np.searchsorted(data['edges_Q_U'],50.25,side='right')-1
                self.assertEqual(data['counts_Q_U'][:,index].sum(),1)
                self.assertEqual(data['counts_Q_U'].sum(),info['retained_points'])

    def test_replot_uses_only_compact_cache_and_rejects_corruption(self):
        with TemporaryDirectory() as tmp:
            root=Path(tmp); paths=make_ns(root/'raw'); output=root/'result'
            evolution.export_cohort(paths,output/'selected',22,1500,40,.7001,20,12,8)
            evolution.save_json(output/'inputs.json',dict(cohorts=['selected'],L=22,cooling_step=50))
            with patch.object(evolution,'load_ns_ensemble',side_effect=AssertionError('No raw data during replot')):
                evolution.render(output)
            for name in ('charge_evolution_full','charge_evolution_target_window','charge_occupancy_full'):
                self.assertGreater((output/f'plots/{name}.png').stat().st_size,0)
                self.assertGreater((output/f'plots/{name}.pdf').stat().st_size,0)
            self.assertTrue((output/'selected/stream_Q_U_target_window.png').exists())
            with (output/'selected/charge_evolution.npz').open('ab') as file:
                file.write(b'corrupt')
            with self.assertRaisesRegex(ValueError,'hash mismatch'):
                evolution.read_exports(output)

    def test_wrong_depth_or_proposals_are_rejected_before_export(self):
        with TemporaryDirectory() as tmp:
            root=Path(tmp); paths=make_ns(root/'raw')
            for proposals,depth in ((1501,40),(1500,39)):
                with self.assertRaises(ValueError):
                    evolution.export_cohort(paths,root/'rejected',22,proposals,depth)
                self.assertFalse((root/'rejected').exists())

    def test_requested_cooling_uses_actual_sweep_count(self):
        with TemporaryDirectory() as tmp:
            root=Path(tmp); paths=make_ns(root/'raw')
            for path in paths:
                values=np.loadtxt(path/'topo.dat'); values[values[:,1]==0,2:]+=10
                np.savetxt(path/'topo.dat',values)
            info=evolution.export_cohort(paths,root/'uncooked',22,1500,40,.7001,10,9,5,cooling_step=0)
            self.assertEqual(info['cooling_step'],0)
            with np.load(root/'uncooked/charge_evolution.npz') as data:
                self.assertGreater(data['trace_q'][:,0].min(),5)
            with self.assertRaises(ValueError):
                evolution.export_cohort(paths,root/'bad_cooling',22,1500,40,cooling_step=1)

    def test_explicit_n21_cli_uses_correct_beta_weight_and_depth(self):
        with TemporaryDirectory() as tmp:
            root = Path(tmp)
            paths = make_ns(root / "raw")
            for path in paths:
                config = path / "input.conf"
                config.write_text(config.read_text().replace("22 22", "72 72").replace(
                    "beta 0.7", "beta 0.60").replace("upd 1500", "upd 31000"))
                log = path / "log.dat"
                log.write_text(log.read_text().replace("N = 4", "N = 21"))
            output = root / "export"
            argv = ["charge_evolution", "analyze", "--ns", *map(str, paths), "--lattice", "72",
                    "--cpn-n", "21", "--source-beta", "0.60", "--target-beta", "0.61",
                    "--proposals", "31000", "--updates", "40", "--output", str(output)]
            with patch.object(sys, "argv", argv):
                evolution.main()
            self.assertTrue((output / "completed").is_file())
            self.assertTrue((output / "plots/charge_occupancy_full.pdf").is_file())
            info = json.loads((output / "inputs.json").read_text(encoding="utf-8"))
            self.assertEqual((info["cpn_n"], info["L"], info["source_beta"], info["target_beta"]),
                             (21, 72, .60, .61))
            _, arrays = evolution.load_ns_ensemble(paths, cpn_n=21, source_beta=.60)
            data = evolution.combine_streams(evolution.common_prefix(arrays, 40, 50))
            logw = data.log_weight - (.61 - .60) * 2 * 21 * 72**2 * data.observables["action_density"]
            weights = np.exp(logw - logw.max())
            weights /= weights.sum()
            with np.load(output / "selected/charge_evolution.npz") as cache:
                np.testing.assert_allclose(cache["target_mass"],
                    np.histogram(-data.log_x, bins=cache["depth_edges"], weights=weights)[0],
                    atol=1e-12)


if __name__=='__main__':
    unittest.main()
