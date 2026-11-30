#!/usr/bin/env python3
"""Analyze a fixed-settings NS expansion, keeping old/fresh cohorts separate."""

import argparse
from functools import partial
import hashlib
import json
from pathlib import Path
import sys
from types import SimpleNamespace

import numpy as np

sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from analyze_nested_sampling import evaluate_at_beta
from N4_volume_benchmark.analyze_sampling_validation import action_diagnostics, stream_count_checks, verify_mcmc_logs
from N4_volume_benchmark.check_ensemble_robustness import save_rows, unpack, write_comparison
from N4_volume_benchmark.compare_action_bins import bin_totals, mcmc_block_totals
from N4_volume_benchmark.export_charge_moments import CHARGES, blocked_charge_moments, load_mc_charges, write_csv
from N4_volume_benchmark.plot_charge_distributions import analyze_distributions
from N4_volume_benchmark.scan_depth import STATISTICS, common_prefix, load_ns_ensemble, scan
from N4_volume_benchmark.scan_stream_count import old_new_differences, result_rows, write_json
from utils.cpn_io import discover_runs, read_config
from utils.mcmc import OBSERVABLES as MC_OBSERVABLES, binning_analysis, load_ensemble
from utils.nest_sampl import bootstrap_nested_sampling

REPO=Path(__file__).resolve().parents[1]
SOURCES=('N4_volume_benchmark/analyze_stream_expansion.py','N4_volume_benchmark/analyze_sampling_validation.py',
         'N4_volume_benchmark/check_ensemble_robustness.py','N4_volume_benchmark/compare_action_bins.py',
         'N4_volume_benchmark/export_charge_moments.py','N4_volume_benchmark/plot_charge_distributions.py',
         'N4_volume_benchmark/scan_depth.py','N4_volume_benchmark/scan_stream_count.py',
         'analyze_nested_sampling.py','utils/nest_sampl.py','utils/mcmc.py','utils/cpn_io.py')


def expansion_statistic(data,*,lattice,targets,reference_beta,edges):
    result={}
    for beta in targets:
        weighted,values=evaluate_at_beta(data,lattice,.7,beta,4)
        result.update({f'{beta}/{key}':values[key] for key in STATISTICS})
        for name,key in CHARGES:
            result[f'{beta}/mean_{name}']=weighted.mean(key)
            result[f'{beta}/mean_{name}_squared']=weighted.weighted_sum(weighted.observables[key]**2)
        if beta==reference_beta:
            result.update({key:values[key] for key in STATISTICS})
            totals=bin_totals(weighted.observables['action_density'],
                (weighted.observables['g0'],weighted.observables['gk']),edges,weighted.weight)
            result.update({f'bins32/{i}':value for i,value in enumerate(totals.ravel())})
    return result


def analyze(args):
    if args.output.exists():
        raise ValueError(f'Refusing to overwrite {args.output}')
    old_paths=discover_runs(args.old); fresh_paths=discover_runs(args.fresh)
    if len(old_paths)!=args.expected_old or len(fresh_paths)!=args.expected_fresh or set(old_paths)&set(fresh_paths):
        raise ValueError('Wrong old/fresh counts or overlapping paths')
    paths=old_paths+fresh_paths
    config,data=load_ns_ensemble(paths)
    if (tuple(map(int,config['size'])),int(config['num_single_site_stoc_upd'][0]),int(config['num_live_pts'][0]),
            int(config['num_MC_step'][0]),int(config['meas_every'][0]))!=((args.lattice,args.lattice),args.proposals,50,20,8):
        raise ValueError('Unexpected NS expansion parameters')
    if any(len(chain)-1!=args.updates for chain in data):
        raise ValueError('Expected exactly the requested cumulative depth for all streams')
    seeds=[int(read_config(p/'input.conf')['rng_seed'][0]) for p in paths]
    if len(set(seeds))!=len(paths) or min(seeds)<=0:
        raise ValueError('Expected distinct positive NS seeds')
    chains=[c.after_burn_in(20000) for c in load_ensemble(args.mcmc)]
    verify_mcmc_logs(chains,args.lattice,args.reference_beta)
    if len(chains)!=3 or any(len(c.steps)<8192 or c.seed in seeds for c in chains):
        raise ValueError('Expected three independent reference chains with >=16 blocks of 512')
    actions=np.concatenate([c.action_density[:len(c.steps)//512*512] for c in chains])
    edges=np.quantile(actions,np.linspace(.005,.995,33))
    cutoff=max(chain[args.updates,0] for chain in data)
    if np.any(np.diff(edges)<=0) or cutoff>=edges[0]:
        raise ValueError('Invalid action bins or insufficient common energy support')
    streams=common_prefix(data,args.updates,50)
    blocks=mcmc_block_totals(chains,512,edges)
    mc=next(r for r in binning_analysis(chains) if r.block_size==512)
    reference={k:dict(estimate=float(v),se=float(e)) for k,v,e in zip(MC_OBSERVABLES,mc.estimate,mc.standard_error)}
    settings=dict(bins=32,mcmc_reference=reference)
    count=len(paths); old_count=len(old_paths)
    args.output.mkdir(parents=True)
    metadata=dict(L=args.lattice,cpn_n=4,source_beta=.7,theta=0,proposals=args.proposals,updates=args.updates,
        targets=args.targets,reference_beta=args.reference_beta,NS_streams=count,old_streams=old_count,
        fresh_streams=len(fresh_paths),NS_paths=[str(p) for p in paths],old_paths=[str(p) for p in old_paths],
        fresh_paths=[str(p) for p in fresh_paths],seeds=seeds,mcmc=str(args.mcmc),
        burn_in_MC_steps=20000,block_size_measurements=512,bootstrap=args.bootstrap,joint_draws=args.joint_draws,
        seed=args.seed,bin_edges=edges.tolist(),common_epsilon_cutoff=float(cutoff),
        source_hashes={p:hashlib.sha256((REPO/p).read_bytes()).hexdigest() for p in SOURCES})
    write_json(args.output/'inputs.json',metadata)
    save_rows(args.output/'streams.csv',[dict(index=i,cohort='old' if i<old_count else 'fresh',path=str(p),seed=seeds[i])
                                        for i,p in enumerate(paths)])
    stat=partial(expansion_statistic,lattice=args.lattice,targets=args.targets,
                 reference_beta=args.reference_beta,edges=edges)
    results={}; canonical=[]; full_values=None; full_errors=None
    groups=[(f'full{count}',list(range(count))), (f'old{old_count}',list(range(old_count))),
            (f'fresh{len(fresh_paths)}',list(range(old_count,count)))]
    for index,(label,ids) in enumerate(groups):
        print(f'L{args.lattice}: bootstrap {label}, betas {args.targets}',flush=True)
        values,errors,draws=bootstrap_nested_sampling([streams[i] for i in ids],stat,args.bootstrap,args.seed+index)
        rows,bins=result_rows(label,ids,values,errors,draws,edges,blocks,settings)
        results[label]=dict(observables=rows,bins=bins)
        write_comparison(args.output/label,edges,unpack(values,32),unpack(draws,32),blocks,
                         args.joint_draws,args.seed+100+index,f'L={args.lattice}, beta={args.reference_beta}, {label}')
        action_diagnostics(args.output/label,edges,unpack(values,32),unpack(draws,32),blocks,
                           args.joint_draws,args.seed+200+index,label)
        for beta in args.targets:
            for key in STATISTICS:
                ref=reference.get(key) if beta==args.reference_beta else None
                value=values[f'{beta}/{key}']; error=errors[f'{beta}/{key}']
                delta=None if ref is None else value-ref['estimate']
                se=None if ref is None else float(np.hypot(error,ref['se']))
                canonical.append(dict(subset=label,streams=len(ids),beta=beta,observable=key,estimate=value,
                    bootstrap_se=error,mcmc_mean=None if ref is None else ref['estimate'],
                    mcmc_se=None if ref is None else ref['se'],delta_mcmc=delta,delta_se=se,
                    delta_over_se=None if se is None or se==0 else delta/se))
        if index==0:
            full_values,full_errors=values,errors
    save_rows(args.output/'observables.csv',canonical)
    save_rows(args.output/'reference_observables.csv',[r for result in results.values() for r in result['observables']])
    save_rows(args.output/'old_fresh_differences.csv',old_new_differences(results[groups[1][0]],results[groups[2][0]]))
    stream_count_checks(args,streams,results[groups[0][0]]['observables'])
    print(f'L{args.lattice}: depth scan at beta=1',flush=True)
    save_rows(args.output/'depth.csv',scan(data,args.lattice,50,
              SimpleNamespace(updates=args.depths,targets=[1.],bootstrap=args.bootstrap,seed=args.seed)))
    del data,streams
    # Exact measured-charge moments reuse the full-ensemble canonical bootstrap.
    charge_rows=[]
    for beta in args.targets:
        for name,_ in CHARGES:
            for key in (f'mean_{name}',f'mean_{name}_squared'):
                charge_rows.append(dict(method='NS',L=args.lattice,beta=beta,observable=key,
                    estimate=full_values[f'{beta}/{key}'],standard_error=full_errors[f'{beta}/{key}'],
                    input_file=str(args.output/'inputs.json')))
    mc_charges,mc_info=load_mc_charges(args.mcmc,args.lattice,args.reference_beta,20000)
    estimates,errors,nblocks,dropped=blocked_charge_moments(mc_charges,512)
    keys=[key for name,_ in CHARGES for key in (f'mean_{name}',f'mean_{name}_squared')]
    mc_rows=[dict(method='MCMC',L=args.lattice,beta=args.reference_beta,observable=key,
                 estimate=float(value),standard_error=float(error),input_file=str(args.output/'inputs.json'))
             for key,value,error in zip(keys,estimates,errors)]
    write_csv(args.output/'ns_charge_moments.csv',charge_rows)
    write_csv(args.output/'mcmc_charge_moments.csv',mc_rows)
    write_csv(args.output/'charge_moments.csv',charge_rows+mc_rows)
    metadata.update(MCMC_beta=args.reference_beta,MCMC_chains=mc_info,MCMC_complete_blocks=nblocks,
                    MCMC_dropped_tail_measurements=dropped)
    write_json(args.output/'inputs.json',metadata)
    print(f'L{args.lattice}: charge histograms',flush=True)
    analyze_distributions(paths,args.mcmc,args.output/'charge_distributions',args.lattice,tuple(args.targets),
        args.updates,args.proposals,args.reference_beta,bootstrap=args.bootstrap,seed=args.seed+300,
        burn_in=20000,block_size=512,manifest=args.output/'inputs.json')
    (args.output/'completed').write_text('Expanded NS cohort, depth/count scans, exact charge moments and histograms complete.\n')
    print(f'Completed L{args.lattice}: {args.output}',flush=True)


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--old',type=Path,nargs='+',required=True); p.add_argument('--fresh',type=Path,nargs='+',required=True)
    p.add_argument('--mcmc',type=Path,required=True); p.add_argument('--output',type=Path,required=True)
    for name in ('lattice','proposals','updates','expected-old','expected-fresh'):
        p.add_argument('--'+name,type=int,required=True)
    p.add_argument('--reference-beta',type=float,required=True)
    p.add_argument('--targets',type=float,nargs='+',required=True); p.add_argument('--depths',type=int,nargs='+',required=True)
    p.add_argument('--bootstrap',type=int,default=200); p.add_argument('--joint-draws',type=int,default=1000)
    p.add_argument('--seed',type=int,default=20261130); p.add_argument('--stream-orderings',type=int,default=4)
    p.add_argument('--subset-counts',type=int,nargs='+',default=[8,12,16])
    args=p.parse_args()
    if (args.bootstrap<2 or args.joint_draws<2 or args.seed<0 or args.stream_orderings<0 or
        min(args.expected_old,args.expected_fresh)<2 or not np.isfinite(args.reference_beta) or
        args.reference_beta<.7 or not np.isfinite(args.targets).all() or min(args.targets)<.7):
        p.error('Invalid counts, draws, seed or target beta')
    args.targets=sorted(set(args.targets+[args.reference_beta]))
    args.count_label=f'L{args.lattice}, {args.proposals} proposals'
    try:
        analyze(args)
    except (OSError,ValueError,KeyError) as exc:
        p.error(str(exc))


if __name__=='__main__':
    main()
