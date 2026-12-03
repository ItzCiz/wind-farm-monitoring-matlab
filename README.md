# Wind Farm Monitoring and Analysis: MATLAB Simulation

A MATLAB simulation of small wind turbines sharing one DC bus. It measures how mismatched turbines affect power balance, bus voltage and output stability, and includes a script for sending the results to a ThingSpeak dashboard.

This was my final-year project for BEng Computer Systems Engineering at Middlesex University London (2026). After submitting it I audited my own code, found serious modelling errors, and rebuilt the analysis on standard wind-turbine physics with automated tests. [What I corrected](#what-i-corrected-after-submission) lists the changes.

**This is a simulation only.** No turbine, sensor or microcontroller was used.

![Scenario comparison](images/scenario_comparison.png)

## The problem

When several small turbines feed one DC bus, three questions matter:

1. **Power imbalance:** how unequal are the turbines' outputs?
2. **Voltage mismatch:** how far apart are their generator voltages?
3. **Conversion efficiency:** how much of the wind's energy becomes electricity?

The project aims to put a number on each, and to compare different turbine configurations using the same model.

## Results

Four configurations of four turbines, 60 seconds each, with a fixed random seed. Fluctuation is the average of 1,000 runs, because a single run varies too much to compare fairly. The other columns come from one run.

| Scenario | Imbalance | Mean grid power | Average fluctuation | Largest ramp | Voltage spread |
|---|---|---|---|---|---|
| Different sizes, same wind | 66.2% | 38.2 W | 34.9% | 21.6 W/s | 4.97 V |
| Same size, different winds | 89.5% | 51.7 W | 36.0% | 30.4 W/s | 4.66 V |
| Matched turbines | 0.7% | 18.9 W | 33.7% | 11.0 W/s | 0.04 V |
| Worst case (size and wind vary) | 147.0% | 132.8 W | 38.7% | 89.7 W/s | 3.34 V |

- **Matching the turbines almost removes imbalance and voltage spread.**
- **It steadies the total output only a little.** Most of the fluctuation comes from the gust that all the turbines share, and matching can't remove that. Random turbulence does average out better across equal turbines, so the matched farm was steadier than the worst case in 93% of runs, and steadier than the other two in 66% and 79%.
- **Efficiency is an assumption here, not a finding.** It is about 28% everywhere, because it follows from the chosen power coefficient (0.35) and generator efficiency (0.80).

![Power against RPM](images/power_vs_rpm_detailed.png)

## How it works

```text
project_config.m ──► wind_profile ──► turbine_model ──► farm_metrics ──► figures, CSV
 (all parameters)     wind speed       power, RPM,       imbalance,            │
                                       voltage, current  ramp, spread          ▼
                                                                     thingspeak_upload
                                                                     (optional dashboard)

sample_motor_dataset.csv ──► wind_turbine_analysis ──► figures, CSV   (separate exercise)
```

| Step | Equation |
|---|---|
| Wind speed | mean × (1 + shared gust + independent turbulence) |
| Power in the wind | P = ½ ρ A v³ |
| Electrical power | P × Cp × generator efficiency, zero below 2.5 m/s |
| Rotor speed | RPM = 60 v TSR / (π D) |
| Voltage and current | V = k × RPM, I = P / V |

Imbalance is the standard deviation of the turbines' mean powers divided by their average. Fluctuation is the same calculation applied to total power over time.

## Running it

You need MATLAB R2022a or newer. No toolboxes are needed for the analysis.

From the repository folder:

```matlab
run('matlab/run_all.m')     % all three analyses: figures go to images/, CSVs to results/
runtests('tests')           % the test suite
```

To try other turbines, edit `matlab/project_config.m`.

### ThingSpeak dashboard (optional)

This needs MATLAB's ThingSpeak support and a channel with six fields. Run the analysis first, then:

```matlab
setenv('THINGSPEAK_WRITE_KEY',  'your write key')
setenv('THINGSPEAK_CHANNEL_ID', 'your channel number')
run('matlab/thingspeak_upload.m')     % about 20 minutes
```

Keys are read from environment variables and are never stored in the code. The original upload script was used with a live channel during the project. **This rewritten version has not yet been tested against one.**

## Testing

The suite has 33 tests, and all of them pass in MATLAB R2026b. They cover:

- hand-calculated RPM and power values
- power scaling with wind speed cubed and diameter squared
- output never exceeding the Betz limit
- the metric definitions and input validation
- each analysis script running from start to finish, with repeatable results

The tests show that the code implements the model correctly. They do not show that the model matches a real turbine, which would need measured data.

## What I corrected after submission

| As submitted | Problem | Now |
|---|---|---|
| System efficiency of 80–85% | The formula cancelled out to 83.33% for any input | Electrical energy out ÷ wind energy in |
| Power depended only on wind speed | Rotor size had no effect, and one turbine produced 1 W from 0.35 W of wind | P = ½ ρ A v³ with a power coefficient |
| "Stability metric" of 98.4 | It was total power × 12 | Fluctuation and ramp rate of total power |
| Best and worst scenarios | The names were fixed text | Calculated from the results |
| Single-turbine "efficiency" | It was current ÷ 0.8 A | Labelled as current utilisation |
| MATLAB and Simulink "validated" each other | Both used the same typed-in numbers | No longer claimed |
| Different results on every run | No random seed | Fixed seed |

The main lesson was that code can run cleanly and draw convincing charts while its results mean nothing. I now test calculations against hand-worked values and physical limits.

## Limitations

- The power coefficient is constant, so tip-speed ratio affects RPM and voltage but not power.
- There is no rated-power limit, generator dynamics, wake effects, or DC-DC converter model.
- The single-turbine dataset is synthetic and its current behaves unrealistically. See [datasets/README.md](datasets/README.md).
- The Simulink model is a simple diagram with four constant inputs, kept as submitted. See [simulink/README.md](simulink/README.md).

## Possible next steps

- Make the power coefficient depend on tip-speed ratio
- Drive the Simulink model with the simulated wind
- Model DC-DC converters on the bus
- Compare the model with measurements from a real turbine

## Repository layout

```text
matlab/          analysis scripts, run_all.m and project_config.m
matlab/lib/      turbine model, metrics and plotting helpers
tests/           unit and end-to-end tests
datasets/        synthetic single-turbine dataset
simulink/        Simulink model, as submitted
images/          generated figures
documentation/   notes on the scenario analysis
```

## Author

Muhammad Cezanne Niyaz

I used Claude, an AI assistant, during the original project for the dataset and for bug fixes in the MATLAB code.

Released under the [MIT License](LICENSE).
