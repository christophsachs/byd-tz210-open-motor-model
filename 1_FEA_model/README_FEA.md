# BYD TZ210 reconstruction: FEA model

Full cross-section of the reconstructed 30,511 rpm traction motor as neutral CAD files, with region list, materials and winding data. For any FEA program.

![Preview](BYD_TZ210_preview.png)

## Machine in brief

- 6 poles, 72 slots, hairpin, dual-U rotor (7 magnets per pole)
- stator outer diameter 210 mm, bore 141.8 mm, rotor outer diameter 139.4 mm, air gap 1.2 mm
- stack 145 mm, no skew
- 10 conductors per slot, 20 series turns per phase, 6 parallel paths, star
- R_phase (DC) 10.45 mOhm at 20 C, 14.56 mOhm at 120 C
- end-winding inductance 10.48 uH (not in the geometry, add as external inductance)

## Files

| File | Content |
|---|---|
| `BYD_TZ210_2D.dxf` | 2D cross-section, 1078 closed regions, one layer per region, layer name = region name |
| `BYD_TZ210_2D.step` | same 1078 regions as named planar faces |
| `BYD_TZ210_3D_step.zip` | `BYD_TZ210_3D.step` (zipped): 765 named solids extruded to 145 mm (all regions except air) |
| `BYD_TZ210_magnetization.dxf` | one arrow per magnet, magnetisation direction |
| `BYD_TZ210_regions.csv` | one row per region: class, material, phase, path, polarity, slot, layer, pole, magnet direction, area, point inside |
| `BYD_TZ210_materials.csv` | material data |
| `materials/*.tab`, `materials/*.csv` | B-H curves, H [A/m], B [T] (.tab: two columns, tab separated) |
| `BYD_TZ210_model_data.json` | dimensions, winding, angles, magnet and steel data, reference values, assumptions |
| `BYD_TZ210_preview.pdf`, `.png` | picture of all regions |
| `femm/BYD_TZ210_one_pole_100C.fem` | FEMM model, one pole, antiperiodic boundaries, magnets 100 C |

## Regions

| Class | Count | Name pattern | Material |
|---|---|---|---|
| stator core | 1 | `Stator_Core` | NO20_1200H |
| rotor core | 1 | `Rotor_Core` | NO20_1200H |
| shaft | 1 | `Shaft` | Steel_1030 |
| magnets | 42 | `Magnet_Pxx_a` to `_g` (pole xx) | NdFeB |
| conductors | 720 | `Coil_Sxx_Lyy_P_pol` (slot, layer, phase, pos/neg) | Copper |
| air | 313 | `Air_Gap`, `Air_Pocket_*`, `Air_Slot_*`, `Air_Yoke_Hole_*`, `Air_QAxis_Hole_*` | vacuum |

- region names are identical in DXF (layer), 2D STEP (face) and 3D STEP (solid)
- `point_inside_x_mm`, `point_inside_y_mm`: a point inside each region (for label-based tools)
- areas in `regions.csv` for import checks

## Units and angles

- mm, origin at the shaft centre, x-y plane, counter-clockwise positive
- electrical angle = 3 x mechanical angle
- d-axis of pole 1 (N pole) on +x (0 deg)
- phase axes A, B, C at 225, 345, 105 deg electrical
- rotor turned by -45 deg mechanical: d-axis on the phase-A axis
- slot 1 centre at 2.5 deg mechanical

## Winding

- 240 conductor regions per phase, 120 positive and 120 negative, 1 conductor each
- layer 1 = yoke side, layers 1 to 5 full-pitch belts, layers 6 to 10 shifted by 2 slots (equivalent to 5/6 pitch, kw1 0.925)
- `path` column: parallel path 1 to 6
- current-driven (stranded) model: one winding per phase, 20 series turns, 6 parallel paths
- AC copper loss: solid conductors with an external circuit
- conductor 2.82 x 1.18 mm (3.31 mm2), 0.15 mm liner, 0.09 mm enamel

## Magnets

- sintered NdFeB, N50EH class data-sheet values (grade assumed)
- Br 1.41 T at 20 C, mu_r 1.05, alpha_Br -0.11 %/K: 1.286 T at 100 C
- conductivity 0.667 MS/m, 8 axial segments of 18.1 mm
- parallel magnetisation, direction per magnet: `magnetization_deg`, `mx`, `my` in `regions.csv` (global frame, rotor as drawn)
- clearance 0.10 mm per side between magnet and pocket (air)

## Steel

- NO20-1200H, 0.2 mm, stacking factor 0.97, density 7650 kg/m3, conductivity 1.695 MS/m
- B-H curve: `materials/NO20_1200H_BH.tab` (solid sheet, apply the stacking factor in the tool)
- iron loss p = kh f B^2 + kc (f B)^2 [W/kg]: kh 0.0233, kc 1.667e-5, ke 0 (fit to typical NO20 values, no build factor)
- shaft: 1030 steel curve, `materials/Steel_1030_BH.tab`

## Import, any FEA program

1. Import `BYD_TZ210_2D.step` (named faces) or `BYD_TZ210_2D.dxf` (one layer per region), unit mm
2. Assign materials by region name or by `class` in `regions.csv`
3. Magnets: direction from `mx`, `my` (or the arrows in `BYD_TZ210_magnetization.dxf`), one local coordinate system or direction vector per magnet
4. Windings: group conductor regions by `phase` and `polarity`, 20 series turns, 6 parallel paths
5. Add the end-winding inductance 10.48 uH per phase in the circuit
6. Depth 145 mm, or unzip `BYD_TZ210_3D_step.zip` and use `BYD_TZ210_3D.step` for 3D (air not included)
7. Check: psi_PM, back-EMF and torque against the reference values below

| Program | File to use |
|---|---|
| ANSYS Maxwell, JMAG, Altair Flux, Simcenter MAGNET, COMSOL | 2D STEP or DXF (2D), 3D STEP (3D) |
| Motor-CAD | DXF (custom geometry) |
| FEMM 4.2 / 5 | `femm/BYD_TZ210_one_pole_100C.fem` |
| gmsh, Elmer | 2D STEP (region names read as entity labels) |

## Reference values (magnets 100 C)

| Quantity | Value |
|---|---|
| psi_PM (fundamental, peak, per phase) | 100.1 mVs |
| back-EMF, line to line, per 1000 rpm | 38.5 V rms |
| L_d / L_q, secant at 87 A, incl. end winding | 181 / 672 uH |
| torque at i_d = -665.6 A, i_q = 550.1 A | 493.5 Nm |
| torque at i_d = -808.0 A, i_q = 296.1 A | 395.8 Nm |
| torque at i_d = -769.0 A, i_q = 111.1 A | 167.2 Nm |
| cogging torque | 0.6 Nm peak to peak |

- currents: amplitude-invariant dq, phase peak values, position-averaged

## Assumptions

- reconstruction from public data, not manufacturer data, values are estimates
- stator outer diameter 210 mm from the type code, other lengths traced from the manufacturer's renderings
- stack length 145 mm (from published masses), air gap 1.2 mm (calibrated)
- slot opening 1.4 mm, tooth tip height 1.05 mm
- magnet clearance 0.10 mm per side (calibrated on a 3.0 kg magnet mass)
- magnet grade, 8 axial magnet segments, shaft steel
- no skew, no keyways, no end windings, no housing in the geometry

## Licence

CC BY 4.0, cite: C. Sachs, BYD TZ210 open motor reconstruction, 2026.
