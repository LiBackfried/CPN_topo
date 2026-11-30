#!/usr/bin/env python3
"""Plot measured NS charges against expected source-prior -log X."""

import argparse
import hashlib
import json
from pathlib import Path
import sys

import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.colors import LogNorm
import numpy as np

sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from analyze_nested_sampling import plot_indices
from N4_volume_benchmark.export_charge_moments import CHARGES, scratch_path
from N4_volume_benchmark.scan_depth import common_prefix, load_ns_ensemble
from utils.cpn_io import discover_runs, read_config
from utils.nest_sampl import combine_streams, reweight_beta

REPO=Path(__file__).resolve().parents[1]
COMPARISON=REPO/'N4_L120_res/proposals172800_24streams_analysis_23615831/proposal_comparison/inputs.json'
LABELS=(r'$Q_U$',r'$Q_z$',r'$Q_{\rm plaq}$')
SOURCES=('N4_volume_benchmark/plot_L120_charge_evolution.py','N4_volume_benchmark/scan_depth.py',
         'N4_volume_benchmark/export_charge_moments.py','analyze_nested_sampling.py',
         'utils/nest_sampl.py','utils/cpn_io.py')


def save_json(path,value):
    path.write_text(json.dumps(value,indent=2,allow_nan=False)+'\n',encoding='utf-8')


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def export_cohort(paths,output,lattice,proposals,updates,target_beta=1.,max_points=60000,
                  depth_bins=600,grid_points=2000,cooling_step=None,*,cpn_n=4,source_beta=.7):
    if output.exists():
        raise ValueError(f'Refusing to overwrite {output}')
    if (max_points<2 or depth_bins<1 or grid_points<2 or updates<1 or cpn_n<=0 or
            not np.isfinite([source_beta,target_beta]).all() or not 0<=source_beta<=target_beta):
        raise ValueError('Use positive N and depth/bin counts, >=2 plotted points and 0 <= source beta <= target beta')
    paths=discover_runs(paths)
    config,arrays=load_ns_ensemble(paths,cpn_n=cpn_n,source_beta=source_beta,cooling_step=cooling_step)
    if tuple(map(int,config['size']))!=(lattice,lattice) or int(config['num_single_site_stoc_upd'][0])!=proposals:
        raise ValueError('Unexpected lattice or proposal count')
    if any(len(a)-1!=updates for a in arrays):
        raise ValueError('Expected exactly the requested cumulative depth in each joined stream')
    n_live=int(config['num_live_pts'][0])
    streams=common_prefix(arrays,updates,n_live)
    cutoff=float(max(a[updates,0] for a in arrays))
    data=combine_streams(streams)
    del arrays,streams
    target,_,_=reweight_beta(data,source_beta,target_beta,cpn_n,lattice*lattice)
    x=-data.log_x
    owner=data.observables['stream_index'].astype(np.int16)
    window=np.searchsorted(target.log_z_curve,np.log([.001,.999]))
    window=np.minimum(window,len(x)-1)
    first,last=map(int,window)
    trace=plot_indices(len(x),max_points)
    zoom=first+plot_indices(last-first+1,max_points)
    grid=[]
    for stream in range(len(paths)):
        selected=np.flatnonzero(owner==stream)
        grid.append(selected[plot_indices(len(selected),grid_points)])
    grid=np.concatenate(grid)
    edges=np.linspace(0,float(x[-1]),min(depth_bins,len(x))+1)
    ids=np.minimum(np.searchsorted(edges,x,side='right')-1,len(edges)-2)
    cache=dict(trace_rank=trace,trace_x=x[trace],trace_owner=owner[trace],
               zoom_rank=zoom,zoom_x=x[zoom],zoom_owner=owner[zoom],
               grid_x=x[grid],grid_owner=owner[grid],grid_q_u=data.observables['q_u'][grid],
               depth_edges=edges,source_mass=np.bincount(ids,weights=data.weight,minlength=len(edges)-1),
               target_mass=np.bincount(ids,weights=target.weight,minlength=len(edges)-1),
               trace_epsilon=data.observables['action_density'][trace])
    cache['trace_q']=np.column_stack([data.observables[key][trace] for _,key in CHARGES])
    cache['zoom_q']=np.column_stack([data.observables[key][zoom] for _,key in CHARGES])
    zoom_ranges=[]
    for name,key in CHARGES:
        values=data.observables[key]
        lower=int(np.floor(values.min()+.5)); upper=int(np.floor(values.max()+.5))
        if upper-lower+1>1001:
            raise ValueError(f'{name}: more than 1001 unit-width charge bins')
        q_edges=np.arange(lower,upper+2,dtype=float)-.5
        counts,_,_=np.histogram2d(x,values,bins=(edges,q_edges))
        counts=counts.astype(np.int64)
        if int(counts.sum())!=len(x):
            raise ValueError('Charge-depth occupancy dropped measurements')
        cache[f'counts_{name}']=counts
        cache[f'edges_{name}']=q_edges
        zoom_ranges.append([float(values[first:last+1].min()),float(values[first:last+1].max())])
    if not all(np.isclose(cache[key].sum(),1.,rtol=0,atol=1e-10) for key in ('source_mass','target_mass')):
        raise ValueError('Depth-binned quadrature mass is not normalized')
    output.mkdir(parents=True)
    np.savez_compressed(output/'charge_evolution.npz',**cache)
    metadata=dict(L=lattice,cpn_n=cpn_n,source_beta=source_beta,target_beta=target_beta,theta=0,
        proposals=proposals,updates=updates,streams=len(paths),n_live_per_stream=n_live,
        n_live_effective=data.n_live_effective,
        cooling_step=int(config['num_cool_step'][0]) if cooling_step is None else cooling_step,
        retained_points=len(x),common_epsilon_cutoff=cutoff,minus_log_x_end=float(x[-1]),
        target_window_quantiles=[.001,.999],target_window_x=x[window].tolist(),zoom_charge_ranges=zoom_ranges,
        trace_points=len(trace),zoom_points=len(zoom),grid_points=len(grid),depth_bins=len(edges)-1,
        runs=[dict(path=str(p),seed=int(read_config(p/'input.conf')['rng_seed'][0])) for p in paths],
        x_convention='Expected source-prior shrinkage: -log X_beta0=(global decreasing-energy rank+1)/sum(n_live).',
        source_prior=f'Normalized canonical ensemble at beta={source_beta:g}.',
        trace='Measured dead-point charges, thinned for scatter displays; not a canonical mean or a stationary MCMC time series.',
        occupancy='Every retained dead point counted; each depth slice can be normalized to its observed occupancy fractions.',
        weight_curves='All retained points contribute to normalized source/target quadrature mass per depth bin.',
        cache_sha256=digest(output/'charge_evolution.npz'))
    save_json(output/'inputs.json',metadata)
    return metadata


def read_exports(root):
    metadata=json.loads((root/'inputs.json').read_text(encoding='utf-8'))
    exports={}
    for name in metadata['cohorts']:
        path=root/name
        info=json.loads((path/'inputs.json').read_text(encoding='utf-8'))
        if digest(path/'charge_evolution.npz')!=info['cache_sha256']:
            raise ValueError(f'Charge evolution cache hash mismatch: {name}')
        with np.load(path/'charge_evolution.npz',allow_pickle=False) as values:
            cache={key:values[key] for key in values.files}
        exports[name]=(info,cache)
    return metadata,exports


def finish_figure(fig,path):
    for suffix in ('png','pdf'):
        fig.savefig(path.with_suffix('.'+suffix),dpi=170)
    plt.close(fig)


def render(root):
    metadata,exports=read_exports(root)
    destination=root/'plots'; destination.mkdir(exist_ok=True)
    plt.rcParams.update({'font.size':10,'axes.spines.top':False,'axes.spines.right':False,'pdf.fonttype':42})
    cpn_n=metadata.get('cpn_n',4)
    source_beta=metadata.get('source_beta',.7)
    depth_label=rf'$-\log X_{{\beta_0={source_beta:g}}}$'
    n=len(exports)
    for zoom,stem in ((False,'charge_evolution_full'),(True,'charge_evolution_target_window')):
        fig,axes=plt.subplots(4,n,figsize=(6.8*n,10.5),squeeze=False,sharex='col',
                              constrained_layout=True,gridspec_kw={'height_ratios':[1,1,1,.7]})
        for col,(name,(info,cache)) in enumerate(exports.items()):
            prefix='zoom' if zoom else 'trace'
            window=info['target_window_x']
            for row,label in enumerate(LABELS):
                ax=axes[row,col]
                ax.scatter(cache[prefix+'_x'],cache[prefix+'_q'][:,row],s=2,alpha=.35,rasterized=True)
                ax.axvspan(*window,color='gold',alpha=.12)
                ax.set(ylabel=label)
                if zoom:
                    ranges=[i['zoom_charge_ranges'][row] for i,_ in exports.values()]
                else:
                    charge=CHARGES[row][0]
                    ranges=[(v['edges_'+charge][0],v['edges_'+charge][-1]) for _,v in exports.values()]
                ax.set_ylim(min(r[0] for r in ranges)-.5,max(r[1] for r in ranges)+.5)
                ax.grid(alpha=.2)
            axes[0,col].set_title(f"{info['streams']} streams; {info['proposals']} proposals/update")
            ax=axes[3,col]; centers=(cache['depth_edges'][:-1]+cache['depth_edges'][1:])/2
            for key,label,color in (('source_mass',f'source beta={source_beta:g}','0.4'),('target_mass',f"target beta={info['target_beta']:g}",'C3')):
                density=cache[key]/np.diff(cache['depth_edges'])
                ax.plot(centers,np.where(density>=1e-10,density,np.nan),color=color,label=label)
            ax.set_yscale('log'); ax.set_ylim(bottom=1e-10)
            ax.set(xlabel=depth_label,ylabel='Normalized mass / depth')
            ax.legend(fontsize=8)
            low,high=window if zoom else (0,info['minus_log_x_end'])
            padding=max((high-low)*.03,1/info['n_live_effective']) if zoom else 0
            ax.set_xlim(max(0,low-padding),high+padding)
        title=f"N={cpn_n}, L={metadata['L']} charge versus depth at {metadata['cooling_step']} cooling sweeps"
        fig.suptitle(title,fontsize=13)
        fig.supxlabel('Gold: 0.1%–99.9% target-weight region. Scatter is thinned; weight curves use all retained points.\n'
                      'Changing NS constraint: this is a dead-point sequence, not a stationary MCMC history.',fontsize=9)
        finish_figure(fig,destination/stem)
    fig,axes=plt.subplots(3,n,figsize=(6.8*n,9),squeeze=False,sharex='col',constrained_layout=True)
    for col,(name,(info,cache)) in enumerate(exports.items()):
        for row,(charge,_) in enumerate(CHARGES):
            counts=cache['counts_'+charge]
            total=counts.sum(axis=1,keepdims=True)
            fractions=np.divide(counts,total,out=np.zeros_like(counts,dtype=float),where=total>0)
            shading=axes[row,col].pcolormesh(cache['depth_edges'],cache['edges_'+charge],
                np.ma.masked_equal(fractions.T,0),norm=LogNorm(vmin=1e-5,vmax=1.),cmap='viridis',rasterized=True)
            for x in info['target_window_x']:
                axes[row,col].axvline(x,color='C3',linestyle='--',linewidth=.8)
            axes[row,col].set(ylabel=LABELS[row])
        axes[0,col].set_title(f"{info['streams']} streams; {info['proposals']} proposals/update")
        axes[-1,col].set_xlabel(depth_label)
    fig.colorbar(shading,ax=axes,label='Fraction of dead points in each depth slice (unweighted)',shrink=.8)
    fig.suptitle(f"N={cpn_n}, L={metadata['L']} charge occupancy\nDashed lines bound the target-weight region")
    finish_figure(fig,destination/'charge_occupancy_full')
    for name,(info,cache) in exports.items():
        for zoom in (False,True):
            columns=min(4,info['streams']); rows=(info['streams']+columns-1)//columns
            fig,axes=plt.subplots(rows,columns,figsize=(3.3*columns,1.9*rows),squeeze=False,
                                  sharex=True,sharey=True,constrained_layout=True)
            prefix='zoom' if zoom else 'grid'
            charge=cache['zoom_q'][:,0] if zoom else cache['grid_q_u']
            for stream,run in enumerate(info['runs']):
                ax=axes.flat[stream]; take=cache[prefix+'_owner']==stream
                ax.scatter(cache[prefix+'_x'][take],charge[take],s=2,alpha=.4,rasterized=True)
                ax.axvspan(*info['target_window_x'],color='gold',alpha=.15)
                ax.set_title(f"{stream+1}: seed {run['seed']}",fontsize=8)
                if zoom:
                    low,high=info['target_window_x']; padding=max((high-low)*.03,1/info['n_live_effective'])
                    ax.set_xlim(max(0,low-padding),high+padding)
                else:
                    ax.set_xlim(0,info['minus_log_x_end'])
                ax.grid(alpha=.15)
            for ax in list(axes.flat)[info['streams']:]:
                ax.axis('off')
            fig.suptitle(f"{name}: Q_U by independent stream; global energy-ordered source-prior X",fontsize=12)
            fig.supxlabel(depth_label); fig.supylabel(r'$Q_U$')
            suffix='target_window' if zoom else 'full'
            finish_figure(fig,root/name/f'stream_Q_U_{suffix}')
    save_json(destination/'plot_inputs.json',dict(export=str(root.resolve()),
        metadata_sha256=digest(root/'inputs.json'),cache_hashes={name:info['cache_sha256'] for name,(info,_) in exports.items()}))


def analyze(args):
    if args.output.exists():
        raise ValueError(f'Refusing to overwrite {args.output}')
    if args.ns:
        if args.lattice is None or args.proposals is None or args.updates is None:
            raise ValueError('Explicit --ns requires --lattice, --proposals and --updates')
        selections={'selected':(discover_runs(args.ns),args.proposals)}
        lattice=args.lattice; updates=args.updates; manifest=None
    else:
        if (args.cpn_n,args.source_beta)!=(4,.7):
            raise ValueError('Custom N and source beta require explicit --ns paths')
        manifest=args.comparison
        saved=json.loads(manifest.read_text(encoding='utf-8'))
        if saved['updates']!=300000 or len(saved['baseline'])!=6 or len(saved['control'])!=6:
            raise ValueError('Expected the completed matched L120 24-stream comparison')
        lattice=120; updates=300000
        selections={name:(discover_runs([scratch_path(p,args.scratch_root) for p in saved[key]]),proposals)
            for name,key,proposals in (('baseline24','baseline',86400),('control24','control',172800))}
        if any(len(paths)!=24 for paths,_ in selections.values()):
            raise ValueError('Expected 24 streams per proposal cohort')
    seeds=[int(read_config(p/'input.conf')['rng_seed'][0]) for paths,_ in selections.values() for p in paths]
    if len(set(seeds))!=len(seeds) or min(seeds)<=0:
        raise ValueError('Need distinct positive seeds across selected NS streams')
    args.output.mkdir(parents=True)
    metadata=dict(L=lattice,cpn_n=args.cpn_n,source_beta=args.source_beta,target_beta=args.target_beta,cohorts=list(selections),
        updates=updates,comparison=str(manifest) if manifest else None,
        comparison_sha256=digest(manifest) if manifest else None,
        source_hashes={p:digest(REPO/p) for p in SOURCES})
    cooling=[]
    for name,(paths,proposals) in selections.items():
        print(f'Exporting {name}: {len(paths)} complete histories',flush=True)
        info=export_cohort(paths,args.output/name,lattice,proposals,updates,args.target_beta,
                           args.max_points,args.depth_bins,args.grid_points,args.cooling_step,
                           cpn_n=args.cpn_n,source_beta=args.source_beta)
        cooling.append(info['cooling_step'])
    if len(set(cooling))!=1:
        raise ValueError('Cohorts must use the same cooling step')
    metadata['cooling_step']=cooling[0]
    save_json(args.output/'inputs.json',metadata)
    render(args.output)
    (args.output/'completed').write_text('Charge evolution exported and plotted.\n')
    print(f'Charge evolution output: {args.output}')


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    sub=parser.add_subparsers(dest='mode',required=True)
    run=sub.add_parser('analyze')
    run.add_argument('--comparison',type=Path,default=COMPARISON)
    run.add_argument('--scratch-root',type=Path,default=Path('/scratch/network/users/lb25v444/out_data'))
    run.add_argument('--ns',type=Path,nargs='+')
    run.add_argument('--lattice',type=int)
    run.add_argument('--proposals',type=int)
    run.add_argument('--updates',type=int)
    run.add_argument('--cpn-n',type=int,default=4)
    run.add_argument('--source-beta',type=float,default=.7)
    run.add_argument('--target-beta',type=float,default=1.)
    run.add_argument('--max-points',type=int,default=60000)
    run.add_argument('--depth-bins',type=int,default=600)
    run.add_argument('--grid-points',type=int,default=2000)
    run.add_argument('--cooling-step',type=int,help='Actual cooling sweeps, not a stored-row index; default final recorded step')
    run.add_argument('--output',type=Path,required=True)
    plot=sub.add_parser('plot'); plot.add_argument('root',type=Path)
    args=parser.parse_args()
    try:
        if args.mode=='analyze':
            analyze(args)
        else:
            render(args.root)
    except (OSError,ValueError,KeyError) as exc:
        parser.error(str(exc))


if __name__=='__main__':
    main()
