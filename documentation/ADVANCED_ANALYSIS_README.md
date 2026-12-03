# Advanced Scenario Analysis — `advanced_analysis_multiturbine.m`

> **History note.** This file was first written in weeks 4–6 of the project for the
> original script, which used a "stability score (0–100)" and an "efficiency" that
> was mathematically always 83.33%. Both were replaced during the December 2026
> audit. This version describes the current code.

## What it does
Runs **four wind-farm configurations** through the same physics model
(`matlab/lib/turbine_model.m`) and compares them:

| # | Scenario | What varies |
|---|---|---|
| 1 | Different sizes | Rotor diameter 0.4–1.0 m, same 5 m/s wind |
| 2 | Different winds | Wind 3–7.5 m/s, same 0.7 m rotor |
| 3 | Matched turbines | Nothing — four identical turbines |
| 4 | Worst case | Diameter 0.3–1.2 m **and** wind 2–8 m/s |

## How to run
From the repository root in MATLAB:
```matlab
run('matlab/advanced_analysis_multiturbine.m')
```
It simulates each scenario 1,000 times to average the grid fluctuation, so it can
take up to a minute. Results are identical on every run (fixed random seed).

## Outputs
| File | Content |
|---|---|
| `images/scenario_comparison.png` | Imbalance, grid power, grid fluctuation and voltage spread per scenario |
| `images/power_vs_rpm_detailed.png` | Simulated points and model curve for every turbine in every scenario |
| `images/stability_heatmap.png` | All metrics normalised to the worst scenario (1 = worst) |
| `results/scenario_summary.csv` | All metrics in one table |

## Metrics (see `matlab/lib/farm_metrics.m`)
| Metric | Meaning | Research problem |
|---|---|---|
| Power imbalance (%) | How unequal the turbines' average outputs are: std ÷ mean of turbine means | 1 — power discrepancy |
| Bus voltage spread (V) | Highest minus lowest mean turbine voltage | 2 — voltage instability |
| Grid fluctuation, CV (%) | How much total power varies over time: std ÷ mean of total power. The charts use the average of 1,000 runs | Grid stability |
| Max ramp (W/s) | Largest step change in total power | Grid stability |
| Efficiency (%) | Electrical energy out ÷ wind energy available | 3 — inefficiency |

With a constant power coefficient (Cp = 0.35) and generator efficiency (0.80),
efficiency is ≈ 28% in every scenario — it is a design assumption, not a result,
so it is reported but not used to rank scenarios.

## How to read the results
- Matched turbines remove **imbalance** almost entirely.
- Matching lowers grid **fluctuation** only a little: 33.7% on average, against 34.9%
  (different sizes), 36.0% (different winds) and 38.7% (worst case). Most of it comes
  from the gusts that all turbines share. Independent turbulence averages out better
  when the turbines are equal.
- A single run can show a different order, which is why the script averages 1,000.
- The worst case delivers the most power (its largest turbine is in 8 m/s wind)
  but has by far the highest imbalance and ramp rate.

## Adding your own scenario
Add an entry to `cfg.scenarios` in `matlab/project_config.m`. Each row of
`turbines` is `[diameter_m, TSR, mean_wind_m_per_s]`:
```matlab
cfg.scenarios(end+1).name = 'My test';
cfg.scenarios(end).turbines = [0.5 4 5; 0.7 4 5; 0.9 4 5; 1.1 4 5];
```
All charts, the heatmap and the summary table pick it up automatically.
