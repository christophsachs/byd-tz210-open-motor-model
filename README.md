# BYD TZ210 open motor model

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25379973.svg)](https://doi.org/10.5281/zenodo.25379973)

Open reconstruction of BYD's 30,511 rpm traction motor (TZ210, Super e-Platform) from public data. FEA geometry, operating map, and a two-level inverter drive in PLECS and Simulink.

## Contents

| Folder | Content | Start with |
|---|---|---|
| `1_FEA_model` | full cross-section as DXF and STEP (2D, 3D zipped), regions, materials, winding, FEMM model | `README_FEA.md` |
| `2_PLECS_model` | PLECS 5.0 model: inverter, PMSM with flux maps, dq control, SVPWM | `README.md` |
| `3_Simulink_model` | Simulink twin of the PLECS model (basic blocks only) | `README.md` |
| `4_operating_map` | speed-torque map with currents, voltages, losses, efficiency, envelope | `README.md` |

## Machine in brief

- permanent-magnet synchronous machine, 6 poles, 72 slots, hairpin winding, dual-U rotor
- stator outer diameter 210 mm, stack 145 mm, air gap 1.2 mm
- 20 series turns, 6 parallel paths, star
- limits used in the models: 865.2 A, 523.1 V (phase peak), DC link 945 V
- psi_PM 100.1 mVs, L_d / L_q 181 / 672 uH (magnets 100 C)
- model peak torque 493.5 Nm, maximum efficiency 97.9 %

## Conventions

- amplitude-invariant dq transform, phase peak values
- pole pairs p = 3, electrical angle = 3 x mechanical angle
- magnets at 100 C unless stated otherwise

## Limits

- reconstruction from public data and stated assumptions, not manufacturer data
- all values are estimates
- drive models: example controller, ideal switches, loss in the machine model only from Rs

## Citation

C. Sachs, "BYD TZ210 open motor model: FEA geometry, operating map, PLECS and Simulink drive models," version 1.0.0, Zenodo, 2026, doi: [10.5281/zenodo.25379973](https://doi.org/10.5281/zenodo.25379973).

- archive: https://doi.org/10.5281/zenodo.25379973
- code and updates: https://github.com/christophsachs/byd-tz210-open-motor-model
- `CITATION.cff` for reference managers

## Licence

CC BY 4.0 (`LICENSE.txt`)
