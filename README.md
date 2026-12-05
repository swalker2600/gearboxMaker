# gearboxMaker

A configurable, 3D-printable, multi-stage herringbone gearbox in OpenSCAD.
The shafts sit on a circle, so the input and output shafts are in line.

> **Status:** work in progress. Clearances have been checked by calculation.
> Preview every part in OpenSCAD and print the fit test before a full build.

## Requirements

- [OpenSCAD](https://openscad.org/)
- [BOSL2](https://github.com/BelfrySCAD/BOSL2) in your OpenSCAD library folder

## Usage

Open `gearbox.scad`, set `part`, render and export.

| `part` | Output |
|---|---|
| `"assembly"` | Preview of the whole gearbox |
| `"print"` | Gears, spacer sleeves and hub caps |
| `"case"` | All three case parts in a row |
| `"case_bottom"`, `"case_middle"`, `"case_top"` | One case part |
| `"test"` | Fit test pieces: bores, bearing and seal pockets, screw holes, case lip |

Every setting has a comment label in the file. The OpenSCAD console lists
spacer lengths, shaft lengths and screw lengths for your settings.

## Features

- Herringbone gears; intermediate pairs print as one part
- Split clamp hubs on the input and output gears, with two screws per side when tall enough
- Optional D bores for the input and output shafts
- Three-part round case with 608 bearing pockets and 8 x 14 x 6 shaft seals
- Motor mounting holes around the input shaft
- Optional pre-cut idler shaft length (`shaft_length = 100.3` for 100 mm shafts)
- Optional material saving: spoked middle section, ribbed case ends (`lighten_ends`) and open case sides (`open_sides`)

## Hardware for the default settings

5 stages, 22/38 teeth, module 1, 12 mm face width (about 15.4 : 1,
case 120 mm diameter x 98.2 mm).

| Item | Quantity |
|---|---|
| 608 bearings | 11 |
| 8 x 14 x 6 rotary shaft seals | 2 |
| 8 mm idler shafts, up to 82.8 mm long | 4 |
| 8 mm output shaft, at least 51.3 mm to the outside of the case top | 1 |
| M3 x 8 socket head screws and nuts (hubs) | 8 each |
| M3 x 25 or x 30 socket head screws (case, self-tapping into the bottom) | 5 |
| M5 socket head screws (motor; 2.4 mm plus thread depth in the motor) | 4 |

The input shaft is the motor shaft. It needs 28.7 mm from the mounting face to
reach the input hub and 44.4 mm to fill it. It should be round where it passes
through the seal.

## Assembly order

Herringbone teeth cannot slide together lengthwise.

1. Press in the bearings and seals. Bolt the motor to the case bottom.
2. Clamp the input pinion hub. Mesh the pinion and intermediate gears 1-3 as a group, with their bottom sleeves, in the case bottom.
3. Lower the middle section over them, with sleeve 4 in its hole.
4. Mesh intermediate gear 4 with the output gear and bring them in from above.
5. Push the shafts through, clamp the output hub, add the case top and fit the screws.

## License

[GNU General Public License v3.0](LICENSE)
