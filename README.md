# IoT-Based Wind Energy Monitoring System (Final-Year Project)

## Overview
MATLAB and Simulink study of small wind turbines feeding a shared grid, with results published to a ThingSpeak cloud dashboard. Final-year project for PDE3823 (BEng Computer Systems Engineering, Middlesex University London).

## Objectives
- Analyse how rotor speed relates to electrical power using a turbine/motor dataset.
- Simulate several mismatched turbines (different diameter, tip-speed ratio and wind speed) feeding one grid.
- Compare scenarios and their effect on output stability.
- Send per-turbine and total power to an IoT dashboard.

## Technologies Used
MATLAB, Simulink, ThingSpeak (`thingSpeakWrite`), CSV datasets.

## System Architecture
1. `wind_turbine_analysis.m` loads `sample_motor_dataset.csv` (time, voltage, current, RPM, power) and produces the core plots.
2. `multi_turbine_simulation.m` models four turbines with different characteristics and aggregates their output.
3. `advanced_analysis.m` (file `advanced_analysis_multiturbine.m`) runs four scenarios: different sizes, different wind speeds, balanced, worst case.
4. `simulink/wind_farm_demo.slx` is the Simulink model of the farm.
5. `thingspeak_upload.m` writes four turbine powers, the total and a stability value to six ThingSpeak fields every 16 seconds.

## Features
- Time-series, RPM-vs-power, voltage-vs-current and efficiency plots
- Individual, stacked and total multi-turbine output plots
- Scenario comparison and stability heat map
- Cloud dashboard upload

## Implementation
This is a simulation project: the dataset is simulated and the ThingSpeak script publishes simulated values. No microcontroller firmware (for example ESP32 or INA219 code) was found among the project files.

## Results
![RPM vs power](images/plot2_rpm_vs_power.png)
![Scenario comparison](images/scenario_comparison.png)

Other figures are in `images/`; the report, presentation, poster and weekly blog posts are in `documentation/`.

> Not re-run during the November 2026 portfolio audit (no MATLAB on the audit machine). Behaviour described here is taken from the source code and project documents.

## Project Structure
`matlab/`, `simulink/`, `datasets/`, `images/`, `documentation/`.

## Installation and Setup
MATLAB with Simulink. For the upload script, create a ThingSpeak channel with six fields, put your channel ID in the script and set the environment variable `THINGSPEAK_WRITE_KEY` to your write API key. The key is deliberately not stored in the code.

## How to Run
Open MATLAB in `matlab/` with the CSV files on the path and run a script by name, e.g. `wind_turbine_analysis`.

## Future Improvements
Real sensor hardware feeding the same dashboard, measured rather than simulated data, a parameterised Simulink model.

## Skills Demonstrated
MATLAB scripting and plotting, Simulink modelling, data analysis, IoT cloud integration, technical reporting.

Author: Muhammad Cezanne Niyaz
