# gearboxMaker

A configurable, 3D-printable, multi-stage herringbone gearbox in OpenSCAD.
The shafts sit on a circle, so the input and output shafts are in line.

<img src="images/IMG_20261208_042314_679.jpg" alt="Finished gearbox with motor" width="400">

> **Status:** I've printed a working 5-stage 15:1 gearbox with open sides.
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
| `"mount"` | Gearbox mount, standing on end for printing |
| `"mount_assembly"` | Preview of the gearbox in its mount on a board |

Every setting has a comment label in the file. The OpenSCAD console lists
gear ratio, spacer lengths, shaft lengths and screw lengths when building (F5/F6).

## Features

- You choose the number of gear teeth, number of stages (3+), gear thickness, etc., and it builds you a complete gearbox.
- Herringbone gears; intermediate pairs print as one part
- Split clamp hubs on the input and output gears, with two screws per side when tall enough
- Optional D bores for the input and output shafts
- Three-part round case with 608 bearing pockets and 8 x 14 x 6 shaft seals
- Motor mounting holes around the input shaft
- Optional pre-cut idler shaft length (`shaft_length = 100.3` for 100 mm shafts)
- Optional material saving: spoked middle section, ribbed case ends (`lighten_ends`) and open case sides (`open_sides`)
- 6 mm driver holes in the case top and bottom side walls, lined up with the hub screws, so the shaft clamps can be tightened with the sides closed (`hub_access_holes`, `hub_access_hole_d`)
- Clamp-ring mount that screws to a board, sized from the case diameter and shaft position (`mount_*` settings)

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
| M5 socket head screws (motor; 9.5 mm plus thread depth in the motor) | 4 |
| M5 x 20 socket head screws and nuts (mount clamp) | 2 each |
| Countersunk wood screws, 4 mm (mount to board) | 4 |

The input shaft is the motor shaft. It needs 28.7 mm from the mounting face to
reach the input hub and 44.4 mm to fill it. It should be round where it passes
through the seal.

## Build guide

I used Tinmorry PETG-GF (glass fiber PETG) because it works well and doesn't cost
too much.  You can use anything you want.

Get all the bearings pressed in. They should fit snugly so they won't fall out
while you put it together. If your pockets are oversized, a dab of CA glue can help.

Start at the bottom. The case half with the four motor mount holes is the
bottom. Mount the motor first, then the motor pinion gear. The gear with the
longest attached spacer is the first gear after the motor pinion. The gears go
in order, from the longest attached spacer to the shortest next to last (the
output shaft gear is last). Looking from the top, the first one is on the right
side of the motor shaft pinion.

Each gear pair has an attached spacer on top and a separate spacer on the
bottom. The longest attached spacer goes with the shortest separate spacer, the
next longest attached spacer with the next shortest separate spacer, and so on.
Check that each gear slides over the 8 mm shafts. If not, run an 8 mm drill bit
through it.

The easiest way I found was to push the 8 mm shafts into each gear and spacer
to hold them together. Don't push the shaft past the spacer; leave it flush
with the bottom (see the pictures) so the gear pair can slide in sideways and
mesh with the previous gear. Once the gear is in place, push down on the shaft;
as it goes into the bottom bearing it will "click" into place. Go on to the
next gear pair and do the same.

Before the last gear pair, put the middle case plate on. That gear goes on just
like the others: shaft flush with the end of the spacer, get it into place on
top of the middle plate, and pop the shaft down. The last gear is the single
output shaft gear. Put it in place, push the shaft down and tighten the M3
screws onto the shaft. Crank them down well, as all the stress goes here. (I
plan to add support for a bolt-on metal hub for this output gear, but the
two-part shaft clamp works well so far.)

Spin the motor pinion as you go to make sure everything turns freely. If it
doesn't, fix the problem. Don't force plastic gears. It should spin easily and
without any "bumps" in the gear train.

Then put the top case on and run the M3 x 25 screws down into it. It went
together much more easily than I expected, in 5-10 minutes, because all the
parts were prepped correctly.

I printed my case with `open_sides = true`, which makes the hub screws easy to
reach and used less material.  The motor mount was designed to cover the sides.
It allows easy access to the gears (so you can grease and inspect them) and still
keeps them covered so things (dirt/fingers) don't get in there.

With closed sides, turn the shaft until the hub screws line up with the
6 mm access holes in the side wall and reach them with a long 2.5 mm hex driver.

Once you get it all together, run the motor/gearbox for a while to break in the
gears.  Make sure all the hubs are tight enough so that nothing slips under load.
Once it's running smoothly and you have load tested it, lube the gears with
grease.  I used food-grade silicone grease because it doesn't smell or stain.

### Shafts

I made the shafts from one 400 mm linear rod: four 82 mm pieces, plus about
70 mm left over for the output shaft. I cut them with a 1/16" abrasive cutoff
wheel in an angle grinder (hardened rod is hard on a carbide cold saw blade).
To chamfer the ends, I chucked each shaft in a drill, spun it slowly and pushed
it against the spinning angle grinder in my other hand (you can use a bench
grinder too). Check each one slides into a bearing as you go, and take your time
with this step.  You can also set `shaft_length` to
use a fixed shaft length if you have precut shafts of the minimum length or
longer.

The finished gearbox runs smoothly and quietly. Herringbone gears make less
noise than spur gears, and printed ones cost the same, but if you really want
spur gears, set the helix angle to 0 (`ha = 0`).

I wanted the input and output shafts in line because I don't like offset shafts.
To get the shafts in line I had to lay out the shafts in a circle with the first
and last shaft at the same position.  This is why you can't have less than three
stages.  The input and output shafts are in line with each other, but offset from the center of the case.  This creates
a concentric system that allows you to adjust the shaft height by rotating the
gearbox inside the mount.

Update:
With high gear ratios the output shaft produces a lot of torque and the friction between the shaft and split hub may not be enough to hold.  The only gear you need to worry about is the output gear.  All the other gears pairs are printed as a single part that spins freely with the shaft.  The solution is to buy metal hubs and use the output_metal_hub=true option.  Print the output gear solid and then attach the metal hub to the gear with some M3 screws.  The metal hub has steel grub screws that bite into the the shaft.  Take a grinder and grind a flat spot on your shaft where the grub screw will touch.  The flat shaft and steel grub screws will fix the gear to the shaft so that it can't slip.  The weakest point just became the strongest, and your motor will stall or a gear will break.

### Mount

`part = "mount"` makes a split clamp ring that slides over the case and screws
to a board with four countersunk wood screws. Two M5 bolts and nuts close the
ring. The ring bore comes from the case diameter, and `mount_shaft_h` sets the
height of the output shaft above the board. `mount_shaft_dir` sets which way the
output shaft is offset from the case center (270 = straight down). The hub
screw access holes face the same way as the output shaft, so with the default
they point into the pedestal: tighten the hubs before clamping the gearbox in,
or loosen the two M5 bolts and slide it out.

With `mount_lighten = true` the pedestal is two side walls and a center rib
instead of a solid block, and the walls, base and flanges have 45 degree
diamond windows (`mount_window`, `mount_rib`). Printed standing on end, every
opening has a point at the top, so the mount needs no supports.

## Photos

![](images/IMG_20261206_082708_809.jpg)
*Caption*

![](images/IMG_20261206_082722_569.jpg)
*Caption*

![](images/IMG_20261206_082737_631.jpg)
*Caption*

![](images/IMG_20261206_085728_493.jpg)
*Caption*

![](images/IMG_20261206_085809_261.jpg)
*Caption*

![](images/IMG_20261206_085829_252.jpg)
*Caption*

![](images/IMG_20261206_085951_734.jpg)
*Caption*

![](images/IMG_20261206_090101_846.jpg)
*Caption*

![](images/IMG_20261206_090307_668.jpg)
*Caption*

![](images/IMG_20261206_090315_431.jpg)
*Caption*

![](images/IMG_20261206_090331_554.jpg)
*Caption*

![](images/IMG_20261206_090338_622.jpg)
*Caption*

![](images/IMG_20261206_090649_658.jpg)
*Caption*

![](images/IMG_20261206_091918_602.jpg)
*Caption*

![](images/IMG_20261206_102721_095.jpg)
*Caption*

## License

[GNU General Public License v3.0](LICENSE)
