import csv
import json
from pathlib import Path
from tempfile import TemporaryDirectory
from types import SimpleNamespace
import unittest
from unittest.mock import patch

import numpy as np

from N4_volume_benchmark import analyze_stream_expansion as study
from N4_volume_benchmark import plot_charge_distributions as histograms
from test_sampling_validation import mc_fixture
from utils.nest_sampl import NestedSamplingStream, combine_streams


class StreamExpansionTests(unittest.TestCase):
    def test_canonical_charge_moments_match_explicit_weights(self):
        epsilon=np.array([.8,.7,.6]); q=np.array([-2.,1.,3.])
        obs=dict(action_density=epsilon,energy=2*epsilon,g0=4+epsilon,gk=1+epsilon/5,
                 q_u=q,q_z=2*q+.3,q_plaq=.7*q-.1)
        data=combine_streams([NestedSamplingStream(2*epsilon,obs,50)])
        values=study.expansion_statistic(data,lattice=22,targets=[.7,.7001],reference_beta=.7001,
                                          edges=np.linspace(.5,.9,33))
        for beta in (.7,.7001):
            logs=-np.arange(3)/50-(beta-.7)*8*22**2*epsilon
            weights=np.exp(logs-logs.max()); weights/=weights.sum()
            self.assertAlmostEqual(values[f'{beta}/mean_action_density'],weights@epsilon)
            for name,key in study.CHARGES:
                self.assertAlmostEqual(values[f'{beta}/mean_{name}'],weights@obs[key])
                self.assertAlmostEqual(values[f'{beta}/mean_{name}_squared'],weights@obs[key]**2)
        self.assertEqual(values['mean_G0'],values['0.7001/mean_G0'])

    def test_full_old_fresh_analysis_exports_all_betas_and_exact_charge_errors(self):
        with TemporaryDirectory() as tmp:
            root=Path(tmp)
            mc=mc_fixture(root/'mc',count=12288,beta=.9,starts=(1,1,1),cadence=10)
            for chain in mc:
                config=chain.path/'input.conf'
                config.write_text(config.read_text()+'num_MC_step 122880\n')
                (chain.path/'log.dat').write_text('Theory: 2d CP^{N-1} model with N = 4\nSimulation end: done\n')
                rows=[[step,cool,q,2*q+.2,.7*q-.1] for step,q in zip(chain.steps,chain.q_u) for cool in (0,50)]
                np.savetxt(chain.path/'topo.dat',rows)
            data=[]
            for i in range(4):
                path=root/('old' if i<2 else 'fresh')/f'run_{i%2}'
                path.mkdir(parents=True); (path/'dati.dat').touch()
                (path/'input.conf').write_text(f'rng_seed {i+1}\n')
                rng=np.random.default_rng(i); epsilon=np.linspace(.8,.5,4001)+i*1e-7
                q=rng.normal(size=4001)
                data.append(np.column_stack((epsilon,10+rng.normal(size=4001),4+.2*rng.normal(size=4001),q,2*q+.2,.7*q-.1)))
            config=dict(size=['22','22'],num_single_site_stoc_upd=['1500'],num_live_pts=['50'],
                        num_MC_step=['20'],meas_every=['8'],num_cool_step=['50'])
            args=SimpleNamespace(old=[root/'old'],fresh=[root/'fresh'],mcmc=root/'mc',output=root/'result',
                lattice=22,proposals=1500,updates=4000,expected_old=2,expected_fresh=2,
                reference_beta=.9,targets=[.9,1.],depths=[3000,3500,4000],bootstrap=4,
                joint_draws=20,seed=123,stream_orderings=1,subset_counts=[2,3],count_label='Fixture')
            with patch.object(study,'load_ns_ensemble',return_value=(config,data)), \
                 patch.object(histograms,'load_ns_ensemble',return_value=(config,data)), \
                 patch.object(study,'bootstrap_nested_sampling',wraps=study.bootstrap_nested_sampling) as bootstrap:
                study.analyze(args)
            self.assertEqual([len(c.args[0]) for c in bootstrap.call_args_list],[4,2,2])
            for name in ('full4/action_joint.json','old2/joint.json','fresh2/joint.json',
                         'charge_distributions/completed','charge_moments.csv','depth.csv','completed'):
                self.assertTrue((args.output/name).exists(),name)
            with (args.output/'observables.csv').open() as file:
                rows=list(csv.DictReader(file))
            self.assertEqual(len(rows),36)
            self.assertTrue(all(not r['mcmc_mean'] for r in rows if r['beta']=='1.0'))
            with (args.output/'charge_moments.csv').open() as file:
                charges=list(csv.DictReader(file))
            self.assertEqual(len(charges),18)
            full=[r for r in rows if r['subset']=='full4' and r['beta']=='0.9']
            means={r['observable']:float(r['estimate']) for r in charges if r['method']=='NS' and r['beta']=='0.9'}
            chi=next(float(r['estimate']) for r in full if r['observable']=='chi_topological')
            self.assertAlmostEqual((means['mean_Q_U_squared']-means['mean_Q_U']**2)/22**2,chi)
            self.assertEqual(json.loads((args.output/'inputs.json').read_text())['NS_streams'],4)


if __name__=='__main__':
    unittest.main()
