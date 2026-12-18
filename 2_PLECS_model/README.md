# BYD TZ210 reconstruction: PLECS model V3

Two-level inverter, PMSM with flux maps, dq current control, SVPWM. Same content as the Simulink model in `../3_Simulink_model`.

## Files

| File | Content |
|---|---|
| `BYD_TZ210_2L_inverter_V3.plecs` | model, PLECS 5.0 standalone or later |
| `BYD_TZ210_tables_V2.mat` | flux maps and operating map (keep next to the model) |
| `validation_V2.csv` | four test points (runs of V2, same circuit and code as V3) |

V3 = V2 with short bullet notes, circuit, tables, controller and modulator unchanged.

## Quick start

1. Keep both files in one folder, open `BYD_TZ210_2L_inverter_V3.plecs`
2. Simulation > Simulation Parameters > Initializations: edit the USER PARAMETERS block
3. Run (default 15 ms)
4. Open the scopes in `Measurements and scopes`

| Parameter | Default | Meaning |
|---|---|---|
| `n_rpm` | 5000 | imposed speed [rpm], 500 to 30511 |
| `T_ref_Nm` | 493 | torque reference [Nm], clipped to Tmax(n), < 0: generating |
| `Vdc` | 945 | DC-link voltage [V] |
| `fsw` | 20e3 | switching = carrier = sampling frequency [Hz], assumed |
| `Ron` | 1e-3 | MOSFET on-resistance [Ohm], ideal body diode |
| `Cdc` | 1e-3 | DC-link capacitance [F] |
| `Rdc` | 1e-3 | DC source resistance [Ohm] |
| `Rs` | 0.01456 | phase resistance [Ohm], DC, 120 C (10.45 mOhm at 20 C) |

- allow about 10 ms for the transient at high speed
- scripted runs over RPC (port 1080): change the lines `n_rpm` and `T_ref_Nm` in the initialization commands with `plecs.set(model, 'InitializationCommands', text)`, then `plecs.simulate`
- `ModelVars` are applied after the initialization and would leave the initial machine currents at the stored operating point

## Model structure

- Power path: DC source with Rdc, capacitor Cdc, six MOSFETs (Ron), current probes, PMSM (Non-Excited SM with flux tables)
- Shaft: speed source, rotor angle and speed sensors, inertia 0
- Control (subsystems with labelled ports)
  - `Speed and operating point`
  - `Current references`: Tmax(n), loss-optimal i_d*, i_q* over n and |T|/Tmax(n)
  - `dq current controller`: C-Script, PI in dq, flux-map feed-forward, voltage limit, anti-windup
  - `Modulator (SVPWM)`: min-max zero-sequence injection, triangle carrier, no dead time
  - `Measurements and scopes`: scopes, eight outports for scripted runs

## Machine tables

- whole machine, amplitude-invariant dq, p = 3, magnets 100 C
- psi_d, psi_q and incremental inductances on a 10 A grid, i_d -1200 to +150 A, i_q -1200 to +1200 A
- end-winding inductance 10.48 uH inside the tables
- i_d > 0: linear extension (small excursions only)
- Lls = 0.1 uH (the machine block needs a leakage inductance > 0, negligible)
- checks: psi_PM 100.1 mVs, L_d 181 uH, L_q 671 uH (secant at 87 A)

## Controller

- Ts = 1/fsw, sampled at the carrier valley, i_dq = mean over one carrier period
- v_d = Rs i_d* - w_e psi_q(i*) + Kpd (i_d* - i_d) + I_d
- v_q = Rs i_q* + w_e psi_d(i*) + Kpq (i_q* - i_q) + I_q
- fc = fsw/20, Kp = 2 pi fc L_min, Ti = 4/(2 pi fc), L_min: L_d 90.1 uH, L_q 42.0 uH
- at 20 kHz: Kpd 0.566 V/A, Kpq 0.264 V/A, Kid 889 V/(A s), Kiq 414 V/(A s)
- abs(v_dq) <= Vdc/sqrt(3), back-calculation anti-windup, half-sample angle advance
- example controller, not the manufacturer's

## Validation (`validation_V2.csv`)

PLECS 5.0.1, 945 V, 20 kHz, 40 ms runs, metrics over the last whole electrical periods.

| n [rpm] | T_ref [Nm] | Tmax-clipped [Nm] | T mean [Nm] | I1 peak [A] | V1 peak [V] | m |
|---|---|---|---|---|---|---|
| 5000 | 493.5 | 493.17 | 493.14 | 862.8 | 261.3 | 0.479 |
| 14000 | 395.8 | 395.77 | 395.69 | 860.6 | 524.0 | 0.960 |
| 30000 | 167.2 | 167.16 | 166.82 | 777.3 | 523.0 | 0.959 |
| 8372 | 16 | 16.00 | 15.95 | 53.9 | 248.2 | 0.455 |

- m = abs(v_dq) / (Vdc/sqrt(3)), below 1: linear SVPWM range
- DC power - shaft power - copper loss: 0.4 to 1.5 kW at high power (mainly Ron)

## Limits

- reconstruction from public data, not manufacturer data, values are estimates
- position-averaged flux maps: no slot harmonics, no cogging torque
- magnets fixed at 100 C, Rs constant (no AC resistance, no thermal model)
- loss in the machine model: Rs only
- ideal switches with Ron, no dead time, no switching loss
- imposed speed, no inertia
- start: currents at their steady-state references

## Licence

CC BY 4.0, cite: C. Sachs, BYD TZ210 open motor reconstruction, 2026.
