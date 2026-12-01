# Simulink model: `wind_farm_demo.slx`

**Requires MATLAB/Simulink R2025b or newer** (the release it was saved in).

## What the model contains
```
Step (1.8 W) ─┬─► Display "T1: 1.8W"
Step (2.3 W) ─┼─► Display "T2: 2.3W"         ┌─► Display  "Total Grid Power (W)"   → 8.2
Step (1.5 W) ─┼─► Display "T3: 1.5W"   Sum ──┤
Step (2.6 W) ─┴─► Display "T4: 2.6W"  (++++) └─► Gain ×12 ─► Display "Stability Metric" → 98.4
        └──────────► Mux ─► Scope (four constant traces)
```
14 blocks: four Step sources (step at t = 0, so effectively constants), a Sum,
a Gain of 12, a Mux, a Scope and six Display blocks.

## How to read it
- It is an **architecture demonstration**: it shows, as a block diagram, four
  turbine outputs being aggregated on a shared bus.
- The four input values are **typed in by hand**. They are not produced by any
  of the MATLAB scripts in this repository.
- The "Stability Metric" is **total power × 12**. The factor 12 was chosen so that
  8.2 W displays as ≈ 98.4. It rises whenever power rises, so it is a scaled
  power reading, **not a measure of stability**. The MATLAB scripts use proper
  stability measures (see `matlab/lib/farm_metrics.m`).
- The original project described MATLAB and Simulink both showing 8.2 W as
  "independent validation". Because both used the same hand-typed numbers,
  agreement was guaranteed — it confirms the Sum block works, not the model.

## Not changed during the audit
The `.slx` file is kept exactly as submitted: it could not be opened or tested
without Simulink, and editing the file's XML by hand risks corrupting it.

## Possible next step
Feed the model from the MATLAB simulation (From Workspace blocks carrying the
wind time series) and implement `turbine_model` in a MATLAB Function block, so
the Simulink model becomes dynamic rather than four constants.
