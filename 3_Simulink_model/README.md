# BYD TZ210 reconstruction: Simulink model V1

Two-level inverter, PMSM with flux maps, dq current control, SVPWM. Twin of the PLECS model in `../2_PLECS_model`.

![Top level](BYD_TZ210_simulink_top_level.png)

## Files

| File | Content |
|---|---|
| `BYD_TZ210_2L_inverter_V1.slx` | model, MATLAB R2023b or later |
| `BYD_TZ210_2L_inverter_V1_R2018b.slx` | same model exported for R2018b to R2023a (export only, not tested in R2018b) |
| `BYD_TZ210_parameters.m` | all parameters, user block at the top |
| `BYD_TZ210_tables_V2.mat` | flux maps and operating map (keep next to the model) |
| `BYD_TZ210_run_validation.m` | four test points, comparison with PLECS |
| `validation_V1.csv` | result of `BYD_TZ210_run_validation` |
| `BYD_TZ210_simulink_top_level.png` | picture of the top level |

## Requirements

- MATLAB and Simulink only
- basic Simulink blocks, no Simscape, no MATLAB Function blocks, no C compiler

## Quick start

1. Keep all files in one folder, open `BYD_TZ210_2L_inverter_V1.slx`
2. Edit the USER PARAMETERS block in `BYD_TZ210_parameters.m` (or click the blue note in the model)
3. Run (default 15 ms)
4. Double-click `Measurements and scopes`

Parameters load on model open and before every run.

| Parameter | Default | Meaning |
|---|---|---|
| `n_rpm` | 5000 | imposed speed [rpm], 500 to 30511 |
| `T_ref_Nm` | 493 | torque reference [Nm], clipped to Tmax(n), < 0: generating |
| `Vdc` | 945 | DC-link voltage [V] |
| `fsw` | 20e3 | switching = carrier = sampling frequency [Hz], assumed |
| `Ron` | 1e-3 | MOSFET on-resistance [Ohm] |
| `Cdc` | 1e-3 | DC-link capacitance [F] |
| `Rdc` | 1e-3 | DC source resistance [Ohm] |
| `Rs` | 0.01456 | phase resistance [Ohm], DC, 120 C |

- allow about 10 ms for the transient at high speed
- scripted runs: `Simulink.SimulationInput` with `setVariable('n_rpm', ...)` and `setVariable('T_ref_Nm', ...)`, see `BYD_TZ210_run_validation.m`

## Model structure

- Power path
  - `DC link`: source Vdc, series Rdc, capacitor Cdc
  - `Two-level inverter`: ideal switches, Ron, no dead time
  - `PMSM (flux maps)`: psi_d, psi_q(i_d, i_q) tables, incremental inductances, Rs, torque 1.5 p (psi_d i_q - psi_q i_d)
- Shaft: imposed constant speed, rotor angle 0 at t = 0
- Control
  - `Speed and operating point`: n_rpm, T_ref_Nm
  - `Current references`: Tmax(n), loss-optimal i_d*, i_q* tables over n and |T|/Tmax(n)
  - `dq current controller`: sampled at the carrier valley, PI in dq, flux-map feed-forward, voltage limit, anti-windup, half-sample angle advance
  - `Modulator (SVPWM)`: min-max zero-sequence injection, triangle carrier, complementary gates
  - `Measurements and scopes`: three scopes, eight outputs
- `[tag]` blocks: feedback and measurement signals (Goto/From)
- every subsystem carries a short bullet note

## Outputs (logged, `out.yout`)

| # | Signal | Unit |
|---|---|---|
| 1 | i_abc | A |
| 2 | i_dq (mean over the last carrier period) | A |
| 3 | i_dq_ref | A |
| 4 | v_dq (controller output) | V |
| 5 | T_e | Nm |
| 6 | i_dc (DC source current) | A |
| 7 | m = abs(v_dq) / (Vdc/sqrt(3)) | - |
| 8 | T_lim (torque reference after clipping) | Nm |

## Controller

- Ts = 1/fsw, sampled at the carrier valley
- v_d = Rs i_d* - w_e psi_q(i*) + Kpd (i_d* - i_d) + I_d
- v_q = Rs i_q* + w_e psi_d(i*) + Kpq (i_q* - i_q) + I_q
- fc = fsw/20, Kp = 2 pi fc L_min, Ti = 4/(2 pi fc)
- L_min: smallest incremental inductances inside the current circle (L_d 90.1 uH, L_q 42.0 uH)
- at 20 kHz: Kpd 0.566 V/A, Kpq 0.264 V/A, Kid 889 V/(A s), Kiq 414 V/(A s)
- abs(v_dq) <= Vdc/sqrt(3), back-calculation anti-windup
- example controller, not the manufacturer's

## Solver

- ode45, max step 5 us, relative tolerance 1e-4
- `hold m (Ts/2)` in the modulator: forces a solver step at every carrier peak, so narrow pulses near abs(m) = 1 are not missed
- about 1 to 4 s per 40 ms of simulated time (desktop PC)

## Validation against PLECS

40 ms runs, 945 V, 20 kHz, metrics over the last whole electrical periods (`validation_V1.csv`).

| n [rpm] | T_ref [Nm] | T Simulink [Nm] | T PLECS [Nm] | I1 Simulink [A] | I1 PLECS [A] | V1 Simulink [V] | V1 PLECS [V] | m Simulink | m PLECS |
|---|---|---|---|---|---|---|---|---|---|
| 5000 | 493.5 | 493.14 | 493.14 | 862.8 | 862.8 | 261.3 | 261.3 | 0.479 | 0.479 |
| 14000 | 395.8 | 395.69 | 395.69 | 860.6 | 860.6 | 524.0 | 524.0 | 0.960 | 0.960 |
| 30000 | 167.2 | 167.18 | 166.82 | 777.2 | 777.3 | 523.9 | 523.0 | 0.960 | 0.959 |
| 8372 | 16 | 15.95 | 15.95 | 53.9 | 53.9 | 248.2 | 248.2 | 0.455 | 0.455 |

- deviation from PLECS: torque within 0.22 %, current within 0.02 %, voltage within 0.18 %, DC current within 0.33 %
- T_ref 493.5 Nm at 5000 rpm is clipped to Tmax = 493.17 Nm
- rerun: `R = BYD_TZ210_run_validation;` (writes `validation_<date_time>.csv`)

## Limits

- reconstruction from public data, not manufacturer data, values are estimates
- position-averaged flux maps: no slot harmonics, no cogging torque
- magnets fixed at 100 C, Rs constant (no AC resistance, no thermal model)
- loss in the machine model: Rs only
- ideal switches with Ron, no dead time, no switching loss
- imposed speed, no inertia
- start: currents at their steady-state references (no start-up transient)

## Licence

CC BY 4.0, cite: C. Sachs, BYD TZ210 open motor reconstruction, 2026.
