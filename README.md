# Transient Gas Turbine Load Rejection Simulator (ME234AI PBL)

MATLAB model of a 26.4 MW single-shaft heavy-duty gas turbine whose generator
breaker opens suddenly. It couples an unsteady first-law model of the combustor
volume with the rotor, governor and fuel system, and uses CoolProp ideal-gas
property tables for air and combustion products.

## Quick start (MATLAB R2020b or newer, no toolboxes needed)

```matlab
cd matlab          % this folder
gt_app             % interactive simulator (sliders, KPI tiles, plot tabs)
```

Command-line use:

```matlab
par = gt_params();          % defaults (full-load rejection, natural gas)
par.rate_dn = 1.0;          % change any input
R = gt_simulate(par);       % run
R.kpi                       % peak speed, flame-out, trip, ...
figure; gt_plot(gca, R, 'Ts')   % 'speed' 'power' 'temps' 'fuel' 'Ts' 'Pv' 'map' 'exergy'
```

Scripts that reproduce the report:

| Script | What it does |
|---|---|
| `run_validation.m` | first-law closure, hand calculation, tolerance study, Rowen benchmark |
| `run_baseline.m`   | baseline + five scenarios, 8-panel figure |
| `run_sweeps.m`     | valve-rate x minimum-fuel optimisation map and one-at-a-time sensitivities (about 10 min) |

## Files

| File | Role |
|---|---|
| `gt_params.m` | all parameters (machine, control, user inputs) |
| `gt_props.mat` | CoolProp property tables (cp, h, s0 of air and stoichiometric products of 3 fuels) |
| `make_property_tables.m` | regenerates `gt_props.mat` from CoolProp through MATLAB's Python link (optional) |
| `gt_props_load.m`, `gt_mix.m` | table loading, mixture properties and inverse functions |
| `gt_compressor.m`, `gt_turbine.m` | component models (map, Stodola ellipse law) |
| `gt_design.m` | sizes the machine at the ISO design point |
| `gt_steady.m`, `gt_init.m` | steady operating points and the initial condition |
| `gt_algebra.m`, `gt_rhs.m`, `gt_events.m` | ODE right-hand side and trip / flame-out events |
| `gt_simulate.m`, `gt_exergy.m`, `gt_cycle_states.m` | solver driver and post-processing |
| `gt_rowen.m` | Rowen-type benchmark model |
| `gt_plot.m`, `gt_app.m` | plotting and the interactive app |

## Regenerating the property tables (optional)

The simulator only reads `gt_props.mat`, so a live demo never depends on Python.
To rebuild it: `pip install CoolProp`, point MATLAB at that Python with
`pyenv('Version', '<path to python>')`, then run `make_property_tables`.

## Notes

* The model was developed and tested with GNU Octave 8 (`gt_app` uses MATLAB-only
  `uifigure` components and needs MATLAB).
* One run takes about 7 s in Octave; MATLAB is usually several times faster.

## Folder layout

| Folder | Contents |
|---|---|
| `matlab/` | the simulator (run everything from here) |
| `data/`   | results written by the run scripts (`validation.mat`, `scenarios.mat`, `sweeps.mat`) |
| `fig/`    | the 300 dpi figures used in the report and poster |
| `python/` | `make_property_tables.py` (CoolProp tables) and `make_figures.py` (report figures from `data/`) |

Rebuild the figures with `python python/make_figures.py data fig` (needs numpy, scipy, matplotlib).
