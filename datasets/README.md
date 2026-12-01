# Dataset: `sample_motor_dataset.csv`

**Synthetic data — not measured from real hardware.**

| Column | Unit | Range in file |
|---|---|---|
| `Time_s` | s | 0 – 60 (1 s steps, 61 rows) |
| `Voltage_V` | V | 0.55 – 11.39 |
| `Current_A` | A | 0.012 – 0.800 |
| `RPM` | rev/min | 31 – 1142 |
| `Power_W` | W | 0.12 – 4.93 |

## Where it came from
Generated early in the project (February 2026) with AI assistance, to the ranges
0–12 V, 0–0.8 A, 0–1200 RPM, 0–60 s. **The script that generated it was not preserved**,
so the file cannot be regenerated exactly.

## What has been checked (December 2026 audit)
| Property | Result |
|---|---|
| Power = Voltage × Current | Holds to within 0.006 W (rounding) ✔ |
| RPM proportional to voltage | Correlation 0.998, ≈ 97 RPM per volt — consistent with a DC generator ✔ |
| Current vs voltage | **Correlation −0.69**: current is *highest* when voltage is *lowest*. A generator driving a fixed resistive load would show current rising with voltage. ✘ |
| Current clipping | Current is pinned at exactly 0.800 A in 20 of 61 rows (mostly t = 35–59 s). ✘ |
| Power vs RPM | Correlation only 0.48 — a real turbine's power rises strongly with speed. ✘ |

## How it is used
Only by `matlab/wind_turbine_analysis.m`, as a demonstration of data loading,
validation, plotting and statistics. The multi-turbine and scenario analyses
do **not** use this file — they generate their own data from the physics
model in `matlab/lib/turbine_model.m`.

Because the current behaves unphysically, no engineering conclusion should be
drawn from this dataset. The metric previously called "efficiency" in the
single-turbine script is, for this data, simply current ÷ 0.8 A, and is now
labelled *current utilisation*.
