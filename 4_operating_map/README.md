# Operating map

Speed-torque map of the motoring quadrant, loss-optimal operating points, magnets 100 C, copper 120 C.

## Files

| File | Content |
|---|---|
| `BYD_TZ210_operating_map.csv` | 3612 points inside the envelope, 500 to 30,511 rpm |
| `BYD_TZ210_envelope.csv` | maximum torque and power at 64 speeds |
| `BYD_TZ210_key_points.csv` | peak torque, 580 kW at 14,000 rpm, 524 kW at 30,000 rpm, 300 kW, cruise 14 kW, maximum efficiency |

## Basis

- position-averaged flux-linkage maps of the FEA model (`../1_FEA_model`)
- star, 20 series turns, 6 parallel paths
- limits identified from BYD's two published power points at 945 V: U_1 = 523.1 V, I = 865.2 A (phase peak)
- limits are model results, not BYD data
- each point: current angle with the lowest total loss for the torque

## Conventions

- motoring only: n > 0, T > 0
- p = 3, f_el = p n / 60
- amplitude-invariant dq, peak values, d-axis on the magnet N pole
- field weakening: i_d < 0, i_q > 0
- units: kW, Nm, mVs (per phase, all series turns), V, A
- I_rms_A = I_peak_A / sqrt(2)

## Columns of `BYD_TZ210_operating_map.csv`

| Column | Meaning |
|---|---|
| `n_rpm` | speed |
| `T_Nm` | shaft torque, P_mech / omega_m |
| `T_em_Nm` | air-gap torque, T_Nm + P_mech_loss / omega_m (grid step 6.17 Nm) |
| `P_mech_kW` | shaft power |
| `f_el_Hz` | electrical frequency |
| `i_d_A`, `i_q_A` | terminal currents, including the iron-loss current |
| `I_peak_A`, `I_rms_A` | current magnitude |
| `psi_d_mVs`, `psi_q_mVs` | flux linkage at the magnetising current i_mag = i_dq - i_fe (makima in the FEA table), psi_PM = 100.1 mVs |
| `u_d_V`, `u_q_V` | u_d = R_ac i_d - omega psi_q, u_q = R_ac i_q + omega psi_d |
| `U1_peak_V` | sqrt(u_d^2 + u_q^2) |
| `m_945V` | sqrt(3) U1_peak / 945 V (1 = 545.6 V) |
| `cos_phi` | P_in / (1.5 U1_peak I_peak) |
| `R_ac_mOhm` | phase resistance at 120 C with the AC factor at f_el |
| `P_cu_kW` | 1.5 R_ac I_peak^2 |
| `P_fe_kW` | stator iron loss at the fundamental frequency |
| `P_mech_loss_kW` | 0.300 kW (n / 30,511 rpm) + 0.900 kW (n / 30,511 rpm)^3 |
| `P_loss_kW` | P_in - P_mech |
| `eta_pct` | 100 P_mech / P_in |

- P_in = 1.5 (u_d i_d + u_q i_q) at the motor terminals
- iron-loss current i_fe = P_fe / (1.5 omega |psi|^2) [-psi_q, psi_d], i_dq = i_mag + i_fe

## Losses

- copper with AC factor at f_el (1.22 at 700 Hz, 2.01 at 1,525 Hz, R_dc 14.557 mOhm at 120 C)
- stator iron at the fundamental frequency
- friction and windage
- the three terms add up to P_loss within 27 W
- not included: inverter-caused harmonic losses

## Envelope and key points

- envelope: current limit below about 10,200 rpm, voltage limit above
- maximum power 580.2 kW at 14,276 rpm
- envelope values extrapolated by at most one torque step (6.2 Nm) from the map
- eta_pct on the envelope within 0.1 %-points of a direct calculation (94.11 vs 94.06 % at 30,000 rpm)
- key points peak_torque, 580kW_14000rpm, 524kW_30000rpm on the envelope, the others inside the map
- column `source`: direct calculation or interpolated in the map
- P_em_kW = air-gap power T_em omega_m

## Limits

- geometry from public pictures, stack, air gap and turns estimated or calibrated
- model results, not measurements
