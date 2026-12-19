// SPDX-License-Identifier: GPL-3.0-only
// Licensed under the GNU General Public License v3.0; see LICENSE.
// Configurable herringbone gearbox arranged along a circular arc.
// Requires BOSL2: https://github.com/BelfrySCAD/BOSL2
include <BOSL2/std.scad>
include <BOSL2/gears.scad>

/*
directions for assembly:
    Get all the brearings pressed in.  They should fit snug so the won't fall out while
    you are putting it together.  If your pockets are oversized a dab of CA glue can help.
    
    Start at the bottom.  The case half with the four motor mount holes is the bottom. Mount
    up the motor first, then the motor pinon gear.The gear with the longest attached spacer 
    is the first gear after the motor pinon.  The gears go in order with the longest attached spacer first and the shortest next to last (the output shaft gear is last).  Looking 
    from the top, it's on the right side of the motor shaft pinion.  
    
    Each gear pair has an attached spacer on top and a seperate spacer on bottom.  The longest 
    attached spacer goes with shortest seperate spacer.  Then next longest attached spacer goes 
    with the next shortest spacer, and so on.  Check each gear to make sure they will slide over 
    the 8mm shafts.  If not, just run a 8mm drill bit through them.
    
    The easiest way I found was to push the 8mm shafts into each gear and spacer to hold them 
    together.  Don't push the shaft past the spacer.  Leave if flush to the bottom (see pictures)
    so that the gear pair an slide in sideways and mesh with the previous gear.  Once the gear
    is in place then push down on the shaft and as it goes into the bottom bearing hole it 
    will "click" into place.  Go on the the next gear pair and do the same.  Before the last
    gear pair you have to place the middle case plate on.  That gear goes on just the same as the
    others.  Flush up the shaft to the end of the spacer, get it into place (on top of the 
    center case plate) and pop the shaft down.  The last gear is the output shaft single gear
    put it in place, push the shaft down and tighen up the M3 screws onto the shaft.  Crank them
    down good as all the strees goes here.  I plan on adding support for a bolt on metal hub 
    for this output gear, but I don't have the hubs yet and this two part shaft clamp works
    pretty well so far.  Spin the motor pinion as you go to make sure everything spins freely.
    If it doesn't spin freely fix the problem.  Don't force plastic gears.  It should spin easily
    and without any "bumps" in the gearworks.
    
    Then it's a matter of putting the top case on and running some M3x25 screws down into it.  To
    be honest it was a lot easier than I though it was going to be.  It took 5-10mins at most.
    I printed my case without side walls (open_sides=true) so that made tighening the shaft hubs 
    easy.  With side walls it would be a pain
    
    I used one 400mm linear rod to make the shafts.  I cut it up into 4 x 82mm pieces and that
    left me one ~70 shaft, which I used for the ouput shaft.  I cut the shafts with an abrasive
    cutoff wheel (1/16" thick wheel) in my angle grinder.  I have a carbide tiped cold cutting 
    saw, but hardened rods are hard on the blade.  I then stuck the 82mm shafts into my drill
    like a bit and slowly spun them as I pushed the rod against the spinning angle grider in the other hand.  It was a standard dual wielding welder move.  It chamfered them nicely and
    I checked each one as I did them to make sure they would slide into a bearing.  Take your
    time with this step.  They whole thing went together in 5 mins because all the parts were 
    prepped correctly.
    
    The finished gearbox ran smoothly and quietly.  Herringbone gears make less noise than spur 
    gears and since we are 3d printing them they cost the same.  If you really want spur gears just set the helix angle to 0 (config option ha=0).

Changes:
    Added an option to put metal hubs inside the output gear (output_metal_hub=true).  At the 15:1 gear ratio the output drive was slipping on the shaft with the 3d printed split hub. I attached the steel hub with flat head M3 screws.  I then took an angle grinder and ground a flat side on the 8mm output shaft.  The steel hub grips the flat side of the shaft with a steel grub screw. It's a much stronger connection the split hub that relied on friction alone.  The motor now stalls before the output shaft slips.  The flange on the steel hub is 3mm thick and that thickness is counter sunk into the gear.  With a gear thickness (fw) of 12mm that left 8-9mm of material for the M3 screws to self tap into. I printed the output gear soild (100% concentric infill)
*/

// ---------------- Configuration ----------------
part = "print";            // part: What to generate: "assembly", "print" (gears), "case" (all three), "case_bottom", "case_middle", "case_top", "test", "mount", "mount_assembly", "output_gear"
show_case = true;             // show_case: Show the translucent case in the assembly view

stage_count = 5;              // stage_count: Number of gear meshes (reduction stages); shafts = stage_count + 1

pinion_teeth = 22;            // pinion_teeth: Teeth on each small (driving) gear
driven_teeth = 38;            // driven_teeth: Teeth on each large (driven) gear

m        = 1.0;               // m: Gear module: tooth size, mm (mating gears must match)
fw       = 12;                 // fw: Gear thickness (face width), mm
gap      = 1.5;               // gap: Axial gap between gear stages, mm
spacer_inset = 0.5;           // spacer_inset: Joining cylinder radius below the smaller gear's root radius, mm
backlash = 0.1;               // backlash: Tooth backlash passed to BOSL2, mm; increase if gears bind
pa       = 20;                // pa: Pressure angle, degrees
ha       = 30;                // ha: Helix angle, degrees; mating gears use opposite signs

shaft_d  = 8;                 // shaft_d: Shaft diameter, mm
bore_clr = 0.15;              // bore_clr: Radial clearance between shaft and bore, mm

// D shaft options. The flat size is measured from the flat to the opposite
// side of the shaft (7 mm on an 8 mm shaft removes 1 mm).
input_d_shaft  = true;       // input_d_shaft: true = input pinion and hub get a D-shaped bore
input_d_flat   = 7;           // input_d_flat: Input D shaft: distance from flat to opposite side, mm
output_d_shaft = false;       // output_d_shaft: true = output gear and hub get a D-shaped bore
output_d_flat  = 7;           // output_d_flat: Output D shaft: distance from flat to opposite side, mm

// ---------------- Motor mount (bottom case, around the input shaft) -------
motor_hole_count = 4;         // motor_hole_count: Number of motor mounting holes; 0 removes the motor mount
motor_hole_r     = 20;        // motor_hole_r: Motor hole radius from the input shaft axis, mm
motor_hole_angle = 0;         // motor_hole_angle: Angle of the first motor hole, degrees
motor_hole_d     = 5.5;       // motor_hole_d: Motor screw clearance hole diameter (M5), mm
motor_cbore_d    = 9.5;       // motor_cbore_d: Motor screw head counterbore diameter, mm
motor_head_h     = 5.2;       // motor_head_h: Motor screw head counterbore depth (5 mm M5 socket head + 0.2 mm clearance), mm
motor_seat_t     = 2.4;       // motor_seat_t: Minimum material between screw head and motor face, mm

// ---------------- Axial spacers ----------------
// Position the intermediate gears between the case ends.
standoff_d = 12;              // standoff_d: Outside diameter of the axial spacers, mm
end_clear  = 1.4;             // end_clear: Gap from the outermost gear faces to each case end, mm
end_play   = 0.3;             // end_play: Total axial play of each intermediate gear stack, mm
shaft_length = 0;             // shaft_length: Length to design for on the idler shafts, mm (100.3 for pre-cut 100 mm shafts); 0 = shortest

// ---------------- Split clamp hubs ----------------
// Only the input pinion (hub on top) and output gear (hub on bottom).
// Half of each hub is part of the gear; the other half is a loose cap
// pulled against the shaft by M3 x 8 socket head screws and nuts: one on each
// side of the shaft, or two stacked per side when the hub is tall enough.
bearing_w     = 7;            // bearing_w: Bearing width (608), mm
pocket_floor  = 2;            // pocket_floor: Floor under the output bearing in the middle section, mm
hub_gap       = 0.5;          // hub_gap: Running gap between each hub and the middle section, mm
middle_t      = bearing_w + pocket_floor;  // middle_t: Thickness of the middle case section, mm (calculated)
bearing_space = middle_t + 2 * hub_gap;  // bearing_space: Space between input and output hubs, mm (calculated)
neck_h        = 0.6;          // neck_h: Gap between the input pinion face and its hub, mm
hub_min_h     = 7;            // hub_min_h: Minimum clamp hub height, mm
hub_axial_clr = 1;            // hub_axial_clr: Clearance below the output hub when it sits above a gear, mm
hub_r         = 11.4;         // hub_r: Clamp hub outer radius, mm
hub_split     = 0.6;          // hub_split: Gap between fixed hub half and cap (clamping travel), mm
hub_clr       = 0.45;         // hub_clr: Minimum radial clearance from hubs to nearby parts, mm

screw_x       = 7.0;          // screw_x: Hub screw axis distance from the shaft axis, mm
screw_hole_d  = 3.4;          // screw_hole_d: Hub screw clearance hole diameter (M3), mm
head_d        = 5.5;          // head_d: M3 socket head diameter, mm
head_h        = 3.0;          // head_h: M3 socket head height, mm
cbore_d       = 5.9;          // cbore_d: Hub screw head counterbore diameter, mm
nut_af        = 5.5;          // nut_af: M3 nut width across flats, mm
nut_h         = 2.4;          // nut_h: M3 nut thickness, mm
nut_clr       = 0.2;          // nut_clr: Extra width added to nut pockets, mm
max_screw_rows = 2;           // max_screw_rows: Maximum hub screws stacked on each side of the shaft
hub_min_wall   = 0.7;         // hub_min_wall: Minimum wall above, below and between stacked hub screws, mm
seat_y        = 2.8;          // seat_y: Distance from hub split plane to screw head and nut seats, mm

// ---------------- Bolt-on metal output hub ----------------
// Replaces the printed split hub on the output gear with a metal flange hub.
// Only the output gear changes. The next shaft's large gear runs only `gap`
// below the output gear, so nothing wide may stick out under it: the flange
// and the screw heads sit in a pocket in the bottom of the gear, and the
// screws self-tap up into the gear. M3 flat head screws sink into the
// flange's M4 holes and stand less than 1 mm proud of it. The boss hangs below, in the space the
// printed hub used, with its grub screws clear of the gear.
output_metal_hub = true;     // output_metal_hub: true = output gear takes a bolt-on metal flange hub instead of the printed split hub
mhub_flange_d  = 32;          // mhub_flange_d: Metal hub flange diameter, mm
mhub_flange_t  = 3;           // mhub_flange_t: Metal hub flange thickness, mm
mhub_boss_d    = 16;          // mhub_boss_d: Metal hub boss (shaft collar) diameter, mm
mhub_boss_h    = 10;          // mhub_boss_h: Metal hub boss height from the flange, mm
mhub_bolt_r    = 12;          // mhub_bolt_r: Metal hub bolt circle radius, mm
mhub_bolts     = 4;           // mhub_bolts: Number of metal hub bolts
mhub_screw_m   = 3;           // mhub_screw_m: Screw size (3 = M3, 4 = M4), mm
mhub_tap_d     = 2.8;         // mhub_tap_d: Holes in the gear that the screws self-tap into (2.8 for M3, 3.2 for M4), mm
mhub_flat_head = true;        // mhub_flat_head: true = flat (countersunk) head screws, whose length includes the head
mhub_head_d    = 6;           // mhub_head_d: Screw head diameter (M3 flat head 6, M4 socket head 7), mm
mhub_head_h    = 1;           // mhub_head_h: How far the screw heads stand below the flange (M3 flat head in an M4 hole about 1, M4 socket head 4), mm
mhub_grub_z    = 5;           // mhub_grub_z: Grub screw center below the flange face, mm
mhub_clr       = 0.3;         // mhub_clr: Radial clearance around the flange and boss, mm

// ---------------- Case ----------------
case_wall      = 4.8;         // case_wall: Case side wall, and floor outside the end bearing pockets, mm
bearing_od     = 22;          // bearing_od: Bearing outside diameter (608), mm
bearing_fit    = 0.1;        // bearing_fit: Clearance added to the bearing pocket diameter, mm
race_relief_d  = 16;            // race_relief_d: Relief diameter behind the bearings, mm
race_relief_h  = 0.5;         // race_relief_h: Relief depth behind blind bearing pockets, mm
// Rotary shaft seals (8 x 14 x 6) pressed in from outside at the two shaft exits.
seal_od        = 14;            // seal_od: Shaft seal outside diameter, mm
seal_w         = 6;             // seal_w: Shaft seal width (pocket depth), mm
seal_fit       = 0.15;          // seal_fit: Clearance added to the seal pocket diameter, mm
seal_web       = 1.2;           // seal_web: Material between the bearing relief and the seal, mm
seal_hole_d    = 10;            // seal_hole_d: Shaft hole between the bearing and the seal, mm
case_gear_clr  = 1.5;         // case_gear_clr: Radial gap between gears and case side wall, mm
middle_clr     = 0.5;         // middle_clr: Gap around rotating parts in the middle section, mm
lip_w          = 2.6;         // lip_w: Case locating lip base width, mm
lip_h          = 1.8;         // lip_h: Case locating lip height (45 degree face), mm
lip_clr        = 0.2;         // lip_clr: Clearance between lip and its recess, mm
case_top_seat_t  = 4.8;         // case_top_seat_t: Material left under each screw head at the bottom of the case top, mm
case_nut_recess  = 3.0;         // case_nut_recess: Depth of optional nut pockets in the case bottom, mm; 0 = none
case_screw_d   = 3.5;           // case_screw_d: Screw clearance holes in the middle and top case, mm
case_tap_d     = 2.8;           // case_tap_d: Holes in the bottom case that M3 screws self-tap into, mm
case_cbore_d   = 6.2;         // case_cbore_d: Case screw head counterbore diameter, mm
case_post_d    = 9;           // case_post_d: Diameter of the case screw posts, mm
// Material saving. The middle section saves filament at any infill. Ribbed ends
// add cavity walls, so they only save much at about 40% infill or more.
lighten_middle = true;          // lighten_middle: true = spoked middle section with windows
lighten_ends   = true;         // lighten_ends: true = ribbed cavities in the top and bottom floors
skin_t         = 3.2;           // skin_t: Closed outer skin of each case end, mm
boss_wall      = 4;             // boss_wall: Material around each bearing pocket in lightened areas, mm
rib_w          = 4;             // rib_w: Width of the ribs in the case ends, mm
spoke_w        = 8;             // spoke_w: Width of the spokes in the middle section, mm
open_sides     = false;         // open_sides: true = remove the side walls of the case top and bottom except at the screws
pillar_w       = 16;            // pillar_w: Width of each screw pillar left when open_sides is true, mm
// Driver holes in the side walls, lined up with the hub screws, so the shaft
// clamps can be tightened with the case closed. Turn the shaft until the hub
// screws face the holes.
hub_access_holes  = true;       // hub_access_holes: true = holes in the case top and bottom side walls for the hub screws
hub_access_hole_d = 6;          // hub_access_hole_d: Diameter of the hub screw access holes, mm

// ---------------- Gearbox mount ----------------
// A split ring that clamps around the case, on a pedestal with a base plate
// that screws to a board. The gearbox axis lies along Y; the motor face sits
// mount_y0 in front of the ring. Two M5 bolts and nuts close the ring.
mount_shaft_h    = 50.5;        // mount_shaft_h: Height of the output shaft center above the board, mm (50.5 matches the shaft height of peristaltic-pump-v3)
mount_shaft_dir  = 270;         // mount_shaft_dir: Direction of the output shaft from the case center, seen from the output end; 270 = straight down, 0 or 180 = to the side, degrees
mount_fit_clr    = 0.3;         // mount_fit_clr: Radial clearance between the case and the ring, mm
mount_wall       = 1.6;           // mount_wall: Ring wall thickness, mm
mount_clamp_len  = 0;           // mount_clamp_len: Ring length along the gearbox axis, mm; 0 = case height - 20 mm, centered on the case (covers the open side windows)
mount_y0         = 6;           // mount_y0: Distance from the motor face of the case to the ring, mm; used only when mount_clamp_len is not 0
mount_slot_w     = 2;           // mount_slot_w: Width of the clamp slot in the ring, mm
mount_ear_t      = 12;          // mount_ear_t: Thickness of each clamp ear, either side of the slot, mm
mount_ear_above  = 12;          // mount_ear_above: Clamp ear height above the ring, mm
mount_bolt_z_off = 5;           // mount_bolt_z_off: Clamp bolt center above the ring, mm
mount_bolt_inset = 10;          // mount_bolt_inset: Clamp bolt distance from the ring ends, mm
mount_bolt_d     = 5.5;         // mount_bolt_d: Clamp bolt clearance hole (M5), mm
mount_head_d     = 9.5;         // mount_head_d: Clamp bolt head counterbore diameter, mm
mount_head_h     = 5.5;         // mount_head_h: Clamp bolt head counterbore depth, mm
mount_nut_af     = 8.2;         // mount_nut_af: Clamp nut trap width across flats (M5), mm
mount_nut_h      = 4.5;         // mount_nut_h: Clamp nut trap depth, mm
mount_base_t     = 4.8;           // mount_base_t: Base plate thickness, mm
mount_flange     = 20;          // mount_flange: Base plate width beyond the ring on each side, mm
mount_web        = 4.8;           // mount_web: Pedestal side wall thickness, mm
mount_wood_d     = 4.5;         // mount_wood_d: Wood screw clearance hole, mm
mount_wood_head  = 9;           // mount_wood_head: Wood screw countersink diameter, mm
mount_lighten    = true;        // mount_lighten: true = hollow pedestal with diamond windows (prints without supports standing on end)
mount_rib        = 4.8;         // mount_rib: Width of the material left between and around the diamond windows, mm
mount_window     = 24;          // mount_window: Largest diamond window, point to point, mm
mount_wood_inset = 8;           // mount_wood_inset: Wood screw distance from the ends of the base, mm

// Angle between successive shaft centers. 360/stage_count keeps the
// input and output shafts aligned, which the hub layout depends on.
arc_step_deg = 360/stage_count;  // arc_step_deg: Angle between successive shafts around the circle, degrees

// ---------------- Torque estimate ----------------
// Printed with the gears flat, the teeth bend in the layer plane, so use the
// filament's XY values. Defaults are typical printed PETG-GF datasheet values.
mat_tensile  = 46;            // mat_tensile: Printed tensile strength in the layer plane (XY), MPa
mat_flexural = 78;            // mat_flexural: Printed flexural strength in the layer plane (XY), MPa
mat_safety   = 3;             // mat_safety: Divides mat_tensile for the continuous torque rating (fatigue, heat)

$fn = 64;                     // $fn: Number of facets used for circles

// ---------------- Validation ----------------
assert(stage_count >= 3, "stage_count must be at least 3");
assert(pinion_teeth >= 8 && driven_teeth >= 8,
       "Tooth counts must be at least 8");
assert(m > 0 && fw > 0, "Module and face width must be positive");
assert(ha >= 0 && ha < 45, "ha must be between 0 and 45 degrees");

assert(bearing_space >= 0 && neck_h >= 0 && hub_split > 0 && hub_split < 2 * seat_y,
       "Invalid bearing_space or hub_split");

// ---------------- Derived geometry ----------------
cd = gear_dist(               // cd: Center distance between meshing shafts, mm
    mod = m,
    teeth1 = pinion_teeth,
    teeth2 = driven_teeth,
    helical = ha,
    pressure_angle = pa,
    backlash = backlash,
    profile_shift1 = 0,
    profile_shift2 = 0
);

// Radius chosen so adjacent centers are exactly one gear center-distance apart.
arc_radius = cd / (2 * sin(arc_step_deg / 2));  // arc_radius: Radius of the circle that the shafts sit on, mm

function shaft_pos(i) =
    arc_radius * [
        cos(-90 + i * arc_step_deg),
        sin(-90 + i * arc_step_deg)
    ];

bore_d = shaft_d + 2 * bore_clr;  // bore_d: Round bore diameter including clearance, mm
function tip_r(teeth)  = m * teeth / (2 * cos(ha)) + m;
function root_r(teeth) = m * teeth / (2 * cos(ha)) - 1.25 * m;
pinion_outer_r = tip_r(pinion_teeth);  // pinion_outer_r: Small gear tip radius, mm
driven_outer_r = tip_r(driven_teeth);  // driven_outer_r: Large gear tip radius, mm
hardware_r = norm([screw_x + head_d / 2, seat_y + head_h]);  // hardware_r: Farthest reach of a hub screw head from the shaft axis, mm

// Can the output hub pass beside the driven gear one stage below it?
hub_fits_beside = hub_r + hub_clr <= cd - driven_outer_r;  // hub_fits_beside: true if the output hub can pass beside the neighboring large gear

// If it can, all stages use the normal gap. If not, the last gap is
// lengthened so the output hub sits entirely above that gear.
pitch_z = fw + gap;           // pitch_z: Normal height from one stage to the next, mm
inner_z = (stage_count - 2) * pitch_z;  // inner_z: Nominal Z of the next-to-last stage, mm

// Between the input pinion and output gear:
// neck_h + input hub + bearing_space + output hub.
hub_h_base = max(hub_min_h,   // hub_h_base: Clamp hub height before the check below, mm
                 hub_fits_beside ? (inner_z + gap - bearing_space - neck_h) / 2
                                 : inner_z + hub_axial_clr - bearing_space - neck_h);
// With few stages the next-to-last stage has to be lifted above the middle
// section (see upper_z). The output stage sits on top of the output hub, so
// the hubs must then be tall enough to leave a full gap above that lifted stage.
hub_lifted = hub_fits_beside &&  // hub_lifted: true if the next-to-last stage is lifted above the middle section
             inner_z < fw + neck_h + hub_h_base + hub_gap + middle_t + middle_clr;
hub_h = hub_lifted  // hub_h: Clamp hub height, mm
            ? max(hub_h_base, fw + gap + middle_clr - hub_gap)
            : hub_h_base;

last_gap = max(gap,           // last_gap: Gap setting that fixes the Z of the output stage, mm
               hub_fits_beside ? 0 : hub_h + hub_axial_clr,
               neck_h + bearing_space + 2 * hub_h - inner_z);

input_hub_z = fw + neck_h;    // input_hub_z: Z of the bottom of the input hub, mm

// Screws stacked on each side of the shaft: as many as the hub height allows.
screw_rows = max(1, min(max_screw_rows,  // screw_rows: Hub screws on each side of the shaft (calculated)
                        floor((hub_h - hub_min_wall) / (cbore_d + hub_min_wall))));
screw_wall = (hub_h - screw_rows * cbore_d) / (screw_rows + 1);  // screw_wall: Wall above, below and between the hub screw counterbores, mm
function screw_z(k) = screw_wall + cbore_d / 2 + k * (cbore_d + screw_wall);

// The next-to-last stage is lifted, if needed, so the last intermediate
// shaft's large gear sits completely above the middle case section.
mid_top = input_hub_z + hub_h + hub_gap + middle_t;  // mid_top: Top of the middle case section, used to place gears, mm
upper_z = hub_fits_beside ? max(inner_z, mid_top + middle_clr) : inner_z;  // upper_z: Actual Z of the next-to-last stage, mm

function stage_z(i) =
    i == stage_count - 1 ? inner_z + fw + last_gap :
    i == stage_count - 2 ? upper_z : i * pitch_z;

assert(stage_z(stage_count - 1) - upper_z - fw >= 0.8,
       "Not enough axial gap below the output stage; increase gap");

spacer_r = min(root_r(pinion_teeth), root_r(driven_teeth)) - spacer_inset;  // spacer_r: Radius of the cylinder joining each gear pair, mm

// Inner faces of the housing plates.
plate_z0 = -end_clear;        // plate_z0: Z of the inside face of the case bottom, mm
// A longer shaft_length makes the case taller. The extra goes above the gears,
// so the motor shaft length does not change.
shaft_length_min = stage_z(stage_count - 1) + fw + end_clear - plate_z0
                   + 2 * bearing_w;  // shaft_length_min: Shortest idler shaft length that fits the gears, mm
plate_z1 = shaft_length > 0  // plate_z1: Z of the inside face of the case top, mm
               ? plate_z0 + shaft_length - 2 * bearing_w
               : plate_z0 + shaft_length_min - 2 * bearing_w;
assert(shaft_length == 0 || shaft_length >= shaft_length_min - 0.001,
       str("shaft_length is too short; use at least ", shaft_length_min, " mm, or 0"));

assert(end_play >= 0 && end_clear > end_play / 2,
       "end_clear must be greater than half of end_play");
assert(standoff_d >= bore_d + 2.4, "standoff_d leaves too thin a spacer wall");
assert(standoff_d / 2 + hub_clr <= cd - driven_outer_r,
       "Spacers hit an adjacent driven gear; reduce standoff_d");

assert(spacer_inset >= 0 && spacer_r >= bore_d / 2 + 1,
       str("Too few teeth for this shaft: need at least ",
           ceil((bore_d / 2 + 1 + spacer_inset + 1.25 * m) * 2 * cos(ha) / m), " teeth"));
assert(hub_h >= cbore_d + 0.8,
       str("Hub height ", hub_h, " mm is too short for M3 hardware"));
assert(hardware_r <= hub_r, "Screw heads protrude beyond hub_r");
assert(screw_x - cbore_d / 2 > bore_d / 2 - 0.5 && screw_x - screw_hole_d / 2 > bore_d / 2 + 0.6,
       "Screws are too close to the shaft bore");
assert(hub_r + hub_clr <= cd - max(pinion_outer_r, spacer_r),
       "Input hub hits the gears on shaft 1; use more driven teeth or a larger module");
assert(hub_r + hub_clr <= cd - spacer_r,
       "Output hub hits the spacer on the next shaft; increase spacer_inset");
assert(hub_fits_beside || inner_z >= input_hub_z + hub_h + hub_axial_clr,
       "Input hub hits a driven gear; increase stage_count, gap, or driven teeth");

// Direction of the line from shaft i to shaft i+1.
function mesh_angle(i) =
    let(v = shaft_pos(i + 1) - shaft_pos(i)) atan2(v.y, v.x);

// Alternating signs: each pair has opposite helix-angle signs.
function pinion_helix(i) = (i % 2 == 0) ? ha : -ha;
function driven_helix(i) = -pinion_helix(i);

// Tooth phasing, valid for any tooth counts. BOSL2 puts a tooth at +Y
// (90 degrees) when gear_spin = 0, measured here at mid face width.
// Pinion: a tooth points at the driven gear.
// Driven: a gap points back at the pinion (half a tooth pitch offset).
function pinion_phase(i) = mesh_angle(i) - 90;
function driven_phase(i) = mesh_angle(i) + 90 + 180 / driven_teeth;

// ---------------- Gear helper ----------------
// Shaft bore from z = 0 to h. flat = 0 gives a round bore; otherwise a D bore
// with the flat facing +Y after rotating by angle.
module shaft_bore(h, flat = 0, angle = 0) {
    assert(flat == 0 || (flat > shaft_d / 2 && flat < shaft_d),
           "D flat must be between half the shaft diameter and the diameter");
    rotate(angle)
        difference() {
            cylinder(d = bore_d, h = h);
            if (flat > 0)
                translate([-bore_d, flat - shaft_d / 2 + bore_clr, -1])
                    cube([2 * bore_d, bore_d, h + 2]);
        }
}

in_flat  = input_d_shaft ? input_d_flat : 0;  // in_flat: Input D flat size in use; 0 = round bore
out_flat = output_d_shaft ? output_d_flat : 0;  // out_flat: Output D flat size in use; 0 = round bore

module gear(teeth, center, z, helix, phase, flat = 0, angle = 0) {
    difference() {
        translate([center.x, center.y, z])
            spur_gear(
                mod = m,
                teeth = teeth,
                thickness = fw,
                shaft_diam = 0,
                pressure_angle = pa,
                backlash = backlash,
                profile_shift = 0,
                helical = helix,
                herringbone = true,
                gear_spin = phase,
                anchor = BOT
            );
        translate([center.x, center.y, z - 1])
            shaft_bore(fw + 2, flat, angle);
    }
}

// ---------------- Split hub ----------------
// Built from z = 0 to hub_h, split on the XZ plane.
// side = -1: fixed half (screw heads). side = 1: loose cap (nut pockets).
module hub_half(side, flat = 0) {
    difference() {
        cylinder(r = hub_r, h = hub_h);

        // Keep only the requested half, leaving the clamping gap.
        translate([-hub_r - 1, side > 0 ? -hub_r - 1 : -hub_split / 2, -1])
            cube([2 * hub_r + 2, hub_r + 1 + hub_split / 2, hub_h + 2]);

        // Shaft bore.
        // A D flat faces the cap (+Y), so the cap clamps onto it.
        translate([0, 0, -1]) shaft_bore(hub_h + 2, flat);

        for (x = [-screw_x, screw_x], k = [0 : screw_rows - 1])
          translate([x, 0, screw_z(k)]) {
            // Screw clearance hole.
            rotate([90, 0, 0])
                cylinder(d = screw_hole_d, h = 2 * hub_r + 2, center = true);

            if (side > 0)
                // Hex nut pocket in the loose cap. With the cap printed split
                // face down it opens upward, so nothing bridges over it.
                translate([0, seat_y, 0]) rotate([-90, 0, 0])
                    cylinder(d = (nut_af + nut_clr) / cos(30),
                             h = hub_r, $fn = 6);
            else
                // Screw head counterbore in the half that is part of the gear.
                translate([0, -seat_y, 0]) rotate([90, 0, 0])
                    cylinder(d = cbore_d, h = hub_r);
        }
    }
}

// Loose cap laid with its flat split face on the print bed.
module print_cap(flat = 0) {
    translate([0, 0, -hub_split / 2]) rotate([90, 0, 0]) hub_half(1, flat);
}

// Caps face the arc center, so the screw heads face outward for tool access.
function hub_angle(shaft) = -90 + shaft * arc_step_deg + 90;

module hub_part(shaft, z, side, flat = 0) {
    p = shaft_pos(shaft);  // p: XY position of this shaft
    translate([p.x, p.y, z]) rotate(hub_angle(shaft)) hub_half(side, flat);
}

// ---------------- Printed parts ----------------
// Input pinion with the fixed half of its hub on top.
module input_gear() {
    gear(pinion_teeth, shaft_pos(0), stage_z(0),
         pinion_helix(0), pinion_phase(0), in_flat, hub_angle(0));
    // Neck inside the root radius keeps the hub off the meshing gear's face.
    translate([shaft_pos(0).x, shaft_pos(0).y, fw - 0.01])
        difference() {
            cylinder(r = spacer_r, h = neck_h + 0.02);
            translate([0, 0, -1]) shaft_bore(neck_h + 3, in_flat, hub_angle(0));
        }
    hub_part(0, input_hub_z, -1, in_flat);
}

// Output gear with the fixed half of its hub underneath.
module output_gear() {
    last = stage_count - 1;  // last: index of the output stage
    if (output_metal_hub)
        metal_hub_gear();
    else {
        gear(driven_teeth, shaft_pos(stage_count), stage_z(last),
             driven_helix(last), driven_phase(last), out_flat, hub_angle(stage_count));
        hub_part(stage_count, stage_z(last) - hub_h, -1, out_flat);
    }
}

// Metal hub layout, measured up from the bottom face of the output gear.
mhub_pocket = mhub_flange_t + mhub_head_h + 0.2;  // mhub_pocket: Depth of the flange and screw head pocket in the bottom of the output gear, mm
mhub_thread = fw - mhub_pocket;  // mhub_thread: Gear material above the pocket that the screws thread into, mm
// Longest even screw length that ends 0.5 mm inside the top of the gear.
// Flat head lengths are measured from the top of the head.
mhub_screw  = 2 * floor((mhub_flange_t + mhub_thread - 0.5
                         + (mhub_flat_head ? mhub_head_h : 0)) / 2);  // mhub_screw: Screw length to use, mm
mhub_below  = mhub_boss_h - (mhub_head_h + 0.2);  // mhub_below: How far the boss reaches below the output gear, mm
mhub_grub_below = mhub_grub_z - (mhub_head_h + 0.2);  // mhub_grub_below: Grub screw center below the output gear, mm

module metal_hub_checks() {
    assert(mhub_thread >= 4,
           str("Only ", mhub_thread, " mm of gear left for the screws to thread into"));
    assert(mhub_flange_d / 2 + mhub_clr + 1.5 <= root_r(driven_teeth),
           "Metal hub pocket cuts into the output gear teeth");
    assert(stage_z(stage_count - 1) - mhub_below >= mid_z1 + 0.5,
           "Metal hub boss hits the middle case section");
}

module metal_hub_gear() {
    metal_hub_checks();
    last = stage_count - 1;
    p = shaft_pos(stage_count);
    z0 = stage_z(last);  // z0: Z of the bottom face of the output gear
    difference() {
        gear(driven_teeth, p, z0, driven_helix(last), driven_phase(last));
        translate([p.x, p.y, 0]) {
            // Flange and screw head pocket.
            translate([0, 0, z0 - 1])
                cylinder(d = mhub_flange_d + 2 * mhub_clr, h = mhub_pocket + 1, $fn = 120);
            // Shaft.
            translate([0, 0, z0 - 1]) cylinder(d = bore_d, h = fw + 2);
            // Self-tapping screw holes.
            for (k = [0 : mhub_bolts - 1])
                rotate(hub_angle(stage_count) + 45 + k * 360 / mhub_bolts)
                    translate([mhub_bolt_r, 0, z0 - 1])
                        cylinder(d = mhub_tap_d, h = fw + 2, $fn = 32);
        }
    }
}

// Preview of the metal hub and screws in place.
module metal_hub_ghost() {
    last = stage_count - 1;
    p = shaft_pos(stage_count);
    fz = stage_z(last) + mhub_pocket;  // fz: Z of the flange face against the gear
    translate([p.x, p.y, 0]) {
        color("silver") difference() {
            union() {
                translate([0, 0, fz - mhub_flange_t]) cylinder(d = mhub_flange_d, h = mhub_flange_t, $fn = 96);
                translate([0, 0, fz - mhub_flange_t - mhub_boss_h])
                    cylinder(d = mhub_boss_d, h = mhub_boss_h + 0.01, $fn = 64);
            }
            translate([0, 0, fz - mhub_flange_t - mhub_boss_h - 1])
                cylinder(d = shaft_d, h = mhub_boss_h + mhub_flange_t + 2);
        }
        color("dimgray") for (k = [0 : mhub_bolts - 1])
            rotate(hub_angle(stage_count) + 45 + k * 360 / mhub_bolts) translate([mhub_bolt_r, 0, 0]) {
                translate([0, 0, fz - mhub_flange_t - mhub_head_h])
                    cylinder(d = mhub_head_d, h = mhub_head_h, $fn = 24);
                translate([0, 0, fz - mhub_flange_t - (mhub_flat_head ? mhub_head_h : 0)])
                    cylinder(d = mhub_screw_m, h = mhub_screw);
            }
    }
}

// Spacer tube on the shaft at position p, from z0 to z1.
module spacer_tube(p, r, z0, z1) {
    translate([p.x, p.y, z0])
        difference() {
            cylinder(r = r, h = z1 - z0);
            translate([0, 0, -1]) cylinder(d = bore_d, h = z1 - z0 + 2);
        }
}

// Intermediate shaft j: driven gear of stage j-1, joining cylinder, pinion of
// stage j, and the spacer up to the top plate, all one part.
module compound_gear(j) {
    p = shaft_pos(j);  // p: XY position of shaft j
    z0 = stage_z(j - 1) + fw;  // z0: top of the large gear (joining cylinder starts)
    z1 = stage_z(j);  // z1: bottom of the small gear (joining cylinder ends)

    union() {
        gear(driven_teeth, p, stage_z(j - 1),
             driven_helix(j - 1), driven_phase(j - 1));
        translate([p.x, p.y, z0 - 0.01])
            difference() {
                cylinder(r = spacer_r, h = z1 - z0 + 0.02);
                translate([0, 0, -1])
                    cylinder(d = bore_d, h = z1 - z0 + 3);
            }
        gear(pinion_teeth, p, z1, pinion_helix(j), pinion_phase(j));
        spacer_tube(p, standoff_d / 2, z1 + fw - 0.01, plate_z1 - end_play / 2);
    }
}

// Loose spacer between the bottom plate and compound gear j. Separate so the
// large gear can print flat on the bed.
module bottom_spacer(j) {
    spacer_tube(shaft_pos(j), standoff_d / 2,
         plate_z0 + end_play / 2, stage_z(j - 1));
}

module input_cap()  { hub_part(0, input_hub_z, 1, in_flat); }
module output_cap() { if (!output_metal_hub) hub_part(stage_count, stage_z(stage_count - 1) - hub_h, 1, out_flat); }

// ---------------- Gear train ----------------
module gear_train() {
    input_gear();
    for (j = [1 : stage_count - 1]) {
        compound_gear(j);
        color("steelblue") bottom_spacer(j);
    }
    output_gear();
    color("orange") { input_cap(); output_cap(); }
    if (output_metal_hub) metal_hub_ghost();
}

// ---------------- Case ----------------
pocket_d   = bearing_od + bearing_fit;  // pocket_d: Bearing pocket diameter, mm
seal_pocket_d = seal_od + seal_fit;  // seal_pocket_d: Shaft seal pocket diameter, mm
end_t      = max(bearing_w + case_wall,  // end_t: Thickness of the case top end, mm
                 bearing_w + race_relief_h + seal_web + seal_w);
// Clearance from the counterbore at q to the nearest bearing pocket, mm
function motor_pocket_gap(q) =
    min([for (j = [0 : stage_count - 1])
             norm(q - shaft_pos(j)) - (motor_cbore_d + pocket_d) / 2]);
motor_overlap = motor_hole_count > 0 &&  // motor_overlap: true if a motor screw counterbore comes within 1 mm of a bearing pocket
                min([for (k = [0 : motor_hole_count - 1])
                         motor_pocket_gap(motor_hole_pos(k))]) < 1;
// Screw heads that run into a bearing pocket sit below the bearing; otherwise
// the head top is flush with the inside floor.
motor_head_below = motor_overlap ? bearing_w : 0;  // motor_head_below: Depth of the screw head top below the inside floor, mm
motor_cbore_depth = motor_head_below + motor_head_h;  // motor_cbore_depth: Motor screw counterbore depth from the inside floor, mm
bottom_t   = motor_hole_count > 0  // bottom_t: Thickness of the case bottom floor, mm
                 ? max(end_t, motor_cbore_depth + motor_seat_t)
                 : end_t;                     // Thickness of the bottom floor
case_z0    = plate_z0 - bottom_t;  // case_z0: Z of the outside bottom of the case (motor face), mm
case_z1    = plate_z1 + end_t;  // case_z1: Z of the outside top of the case, mm
mid_z0     = input_hub_z + hub_h + hub_gap;  // mid_z0: Z of the bottom of the middle section, mm
mid_z1     = mid_z0 + middle_t;  // mid_z1: Z of the top of the middle section, mm
gear_reach_r = arc_radius + max(pinion_outer_r, driven_outer_r, hub_r) + case_gear_clr;  // gear_reach_r: Case radius needed by the gears, mm
motor_reach_r = motor_hole_count > 0  // motor_reach_r: Case radius needed by the motor screw heads, mm
    ? max([for (k = [0 : motor_hole_count - 1])
               norm(motor_hole_pos(k)) + motor_cbore_d / 2]) + 0.5
    : 0;
case_r_in  = max(gear_reach_r, motor_reach_r);  // case_r_in: Case inside radius, grows to fit the motor holes, mm
// Outside diameter is rounded up to the next whole mm; the wall absorbs the extra.
case_od    = ceil(2 * (case_r_in + case_wall) - 0.001);  // case_od: Case outside diameter, whole mm
case_r_out = case_od / 2;  // case_r_out: Case outside radius, mm
bolt_r     = case_r_in - 2.2;  // bolt_r: Radius of the case screw circle, mm
case_h     = case_z1 - case_z0;  // case_h: Total case height, mm
// The screw heads are sunk deep into the case top.
case_head_recess = case_z1 - mid_z1 - case_top_seat_t;  // case_head_recess: Depth of the screw head counterbores in the case top, mm
// Screw length is measured under the head, from the counterbore seat.
case_screw_max = case_h - case_head_recess;  // case_screw_max: Longest screw that stays inside the case, mm
case_screw_std = 5 * floor(case_screw_max / 5);  // case_screw_std: Longest 5 mm size that stays inside the case, mm
case_grip      = case_z1 - case_head_recess - mid_z0;  // case_grip: Screw length through the top and middle before the bottom case, mm

function bolt_angle(k) = -90 + (k + 0.5) * arc_step_deg;

module case_checks() {
    assert(!open_sides || pillar_w >= case_post_d + 1,
           "pillar_w must be at least case_post_d + 1");
    assert(!lighten_ends || (skin_t >= 2 && skin_t < end_t - 2 && boss_wall >= 2.4),
           "Check skin_t and boss_wall");
    assert(seal_web >= 0.8 && seal_hole_d > shaft_d && seal_hole_d < seal_pocket_d - 2,
           "Check seal_web and seal_hole_d");
    assert(case_wall >= lip_w + lip_clr + join_ovl + 0.6, "case_wall is too thin for the lip");
    assert(case_top_seat_t >= lip_h + lip_clr + 1,
           "case_top_seat_t is too thin above the lip recess");
    assert(case_head_recess >= head_h,
           "case_top_seat_t is too thick to sink the screw heads");
    assert(case_nut_recess >= 0 && case_nut_recess <= bottom_t - 2,
           "case_nut_recess is too deep for the case bottom");
    assert(abs(stage_z(stage_count - 1) - hub_h - hub_gap - mid_z1) < 0.001,
           "Middle section does not fit between the hubs");
    assert(hub_fits_beside,
           "No room for the 608 beside the drive gear; use more pinion teeth (22/47 fits)");
}

module disc(r, z0, z1) {
    translate([0, 0, z0]) cylinder(r = r, h = z1 - z0, $fn = 180);
}

module wall(z0, z1) {
    difference() {
        disc(case_r_out, z0, z1);
        disc(case_r_in, z0 - 1, z1 + 1);
    }
}

// Screw posts merged into the wall, in the open space between gears.
module posts(z0, z1) {
    for (k = [0 : stage_count - 1])
        rotate(bolt_angle(k))
            translate([bolt_r, 0, z0]) cylinder(d = case_post_d, h = z1 - z0);
}

module bolt_holes(d = case_screw_d) {
    for (k = [0 : stage_count - 1])
        rotate(bolt_angle(k))
            translate([bolt_r, 0, case_z0 - 1])
                cylinder(d = d, h = case_h + 2);
}

// Regions around the case screws that are kept when the sides are open.
module pillar_zones(z0, z1) {
    for (k = [0 : stage_count - 1])
        rotate(bolt_angle(k))
            translate([bolt_r - case_post_d, -pillar_w / 2, z0])
                cube([case_r_out - bolt_r + case_post_d + 1, pillar_w, z1 - z0]);
}

// Limits its children to the screw areas when open_sides is true.
module side_trim(z0, z1) {
    if (open_sides)
        intersection() {
            union() children();
            pillar_zones(z0 - 1, z1 + 1);
        }
    else
        children();
}

// Side wall and screw posts of the case top or bottom.
module sides(z0, z1) {
    side_trim(z0, z1) {
        wall(z0, z1);
        posts(z0, z1);
    }
}

// Overlaps used so that joined solids never meet only at a face or sliver.
join_ovl  = 0.5;              // join_ovl: Depth that unioned case features sink into each other, mm
lip_inset = 0.1;              // lip_inset: Lip inner face set back from the wall face, mm
recess_in = 0.1;              // recess_in: Lip recess reach inside the wall face, mm

// Locating lip, standing on the face at height z.
module lip(z) {
    rotate_extrude($fn = 180)
        // The 45 degree face runs on below z, so no corner of the profile
        // lies exactly on the face that the lip is joined to.
        polygon([[case_r_in + lip_inset, z - join_ovl],
                 [case_r_in + lip_w + join_ovl, z - join_ovl],
                 [case_r_in + lip_w - lip_h, z + lip_h],
                 [case_r_in + lip_inset, z + lip_h]]);
}

// Matching recess. Its 45 degree face prints without supports.
module lip_recess(z) {
    rotate_extrude($fn = 180)
        polygon([[case_r_in - recess_in, z - join_ovl],
                 [case_r_in + lip_w + lip_clr + join_ovl, z - join_ovl],
                 [case_r_in + lip_w - lip_h, z + lip_h + lip_clr],
                 [case_r_in - recess_in, z + lip_h + lip_clr]]);
}

// 608 pocket opening at face_z. dir = 1 goes up into the part, -1 down.
// through = true adds a shaft hole and a seal pocket in the outer face.
module bearing_pocket(shaft, face_z, dir, floor_t, through) {
    pocket_at(shaft_pos(shaft), face_z, dir, floor_t, through);
}

// Same pocket at any XY position p (also used by the test part).
module pocket_at(p, face_z, dir, floor_t, through) {
    translate([p.x, p.y, face_z]) scale([1, 1, dir]) {
        translate([0, 0, -join_ovl])
            cylinder(d = pocket_d, h = bearing_w + join_ovl, $fn = 180);
        translate([0, 0, bearing_w - join_ovl])
            cylinder(d = race_relief_d, h = race_relief_h + join_ovl);
        if (through) {
            translate([0, 0, bearing_w - join_ovl])
                cylinder(d = seal_hole_d, h = floor_t + join_ovl + 1);
            translate([0, 0, bearing_w + floor_t - seal_w])
                cylinder(d = seal_pocket_d, h = seal_w + 1, $fn = 180);
        }
    }
}

function motor_hole_pos(k) =
    shaft_pos(0) + motor_hole_r *
        [cos(motor_hole_angle + k * 360 / motor_hole_count),
         sin(motor_hole_angle + k * 360 / motor_hole_count)];

// Counterbored from inside the case. Screws go outward into the motor.
module motor_holes() {
    if (motor_hole_count > 0)
        for (k = [0 : motor_hole_count - 1]) {
            q = motor_hole_pos(k);  // q: XY position of motor hole k
            assert(motor_hole_r - motor_cbore_d / 2 >= seal_pocket_d / 2 + 1,
                   "Motor screw heads hit the input shaft seal pocket; increase motor_hole_r");
            for (b = [0 : stage_count - 1])
                assert(norm(q - bolt_r * [cos(bolt_angle(b)), sin(bolt_angle(b))])
                           >= (motor_cbore_d + case_post_d) / 2,
                       "Motor hole hits a case screw; change motor_hole_angle");
            translate([q.x, q.y, case_z0 - 1])
                cylinder(d = motor_hole_d, h = bottom_t + 2);
            translate([q.x, q.y, plate_z0 - motor_cbore_depth])
                cylinder(d = motor_cbore_d, h = motor_cbore_depth + join_ovl);
        }
}

// ---------------- Material saving ----------------
module rib2d(a, b, w) {
    hull() {
        translate(a) circle(d = w);
        translate(b) circle(d = w);
    }
}

function bolt_pos(k) = bolt_r * [cos(bolt_angle(k)), sin(bolt_angle(k))];

// Removes slivers too narrow to be worth cutting and rounds the corners.
module tidy2d() {
    offset(r = 2) offset(r = -2) children();
}

// Hollows an end floor between z0 and z0 + h. The cavities open toward the
// inside of the case, so both ends still print without supports.
module floor_cavities(z0, h, motor) {
    translate([0, 0, z0])
        linear_extrude(height = h)
            tidy2d()
                difference() {
                    circle(r = case_r_in - recess_in, $fn = 180);
                    for (j = [0 : stage_count - 1]) {
                        p = shaft_pos(j);  // p: XY position of shaft j
                        translate(p) circle(r = pocket_d / 2 + boss_wall);
                        rib2d(p, shaft_pos(j + 1), rib_w);     // Bearing to bearing
                        rib2d([0, 0], p * (case_r_in + 1) / arc_radius, rib_w);  // Hub to wall
                    }
                    for (k = [0 : stage_count - 1])
                        translate(bolt_pos(k)) circle(d = case_post_d + 2);
                    if (motor && motor_hole_count > 0)  // Solid motor mounting area
                        translate(shaft_pos(0))
                            circle(r = motor_hole_r + motor_cbore_d / 2 + 2);
                }
}

// true if a round opening (center c, radius r) cuts across the whole width w
// of a spoke running from a to b.
function cuts_across(c, r, a, b, w) =
    let(d = b - a, u = ((c - a) * d) / (d * d))
    u > 0 && u < 1 && norm(c - a - u * d) + w / 2 <= r;

// true if a gear opening that goes right through the middle section cuts the
// spoke to case screw k in two.
function spoke_severed(k) =
    len([for (j = [1 : stage_count - 1],
              f = j == stage_count - 1 ? [shaft_features(j)[0]] : shaft_features(j))
             if (f[2] + middle_clr > mid_z0
                 && f[2] + middle_clr >= mid_z1 - 0.3   // Goes right through
                 && cuts_across(shaft_pos(j), f[0] + middle_clr,
                                shaft_pos(stage_count), bolt_pos(k), spoke_w))
                 1]) > 0;

// Windows through the middle section. What remains: the outer ring, screw
// bosses, the output bearing boss and spokes from it to the ring and screws.
module middle_windows() {
    out = shaft_pos(stage_count);  // out: XY position of the output shaft
    translate([0, 0, mid_z0 - 1])
        linear_extrude(height = middle_t + 2)
            tidy2d()
                difference() {
                    circle(r = case_r_in - 3, $fn = 180);
                    translate(out) circle(r = pocket_d / 2 + boss_wall + 1);
                    rib2d(out, out * (case_r_in + 1) / arc_radius, spoke_w);
                    for (k = [0 : stage_count - 1]) {
                        translate(bolt_pos(k)) circle(d = case_post_d + 3);
                        if (!spoke_severed(k))  // A cut spoke carries nothing
                            rib2d(out, bolt_pos(k), spoke_w);
                    }
                    // Rings that carry the spokes around the nearby spacer holes.
                    for (j = [1, stage_count - 1])
                        translate(shaft_pos(j))
                            circle(r = standoff_d / 2 + middle_clr + spoke_w / 2 + 1);
                }
}

module case_bottom() {
    case_checks();
    difference() {
        union() {
            disc(case_r_out, case_z0, plate_z0);
            sides(plate_z0 - join_ovl, mid_z0);
            side_trim(mid_z0 - join_ovl, mid_z0 + lip_h) lip(mid_z0);
        }
        // Shaft 0 is the input shaft and passes through.
        for (j = [0 : stage_count - 1])
            bearing_pocket(j, plate_z0, -1, bottom_t - bearing_w, j == 0);
        if (lighten_ends)
            floor_cavities(case_z0 + skin_t, bottom_t - skin_t + join_ovl, true);
        bolt_holes(case_tap_d);   // Screws self-tap into the bottom case.
        motor_holes();
        hub_access(0, input_hub_z);
        // Optional nut pockets.
        if (case_nut_recess > 0)
            for (k = [0 : stage_count - 1])
                rotate(bolt_angle(k))
                    translate([bolt_r, 0, case_z0 - 1])
                        cylinder(d = (nut_af + nut_clr) / cos(30),
                                 h = case_nut_recess + 1, $fn = 6);
    }
}

// Rotating parts on intermediate shaft j: [radius, z bottom, z top].
function shaft_features(j) = [
    [standoff_d / 2, plate_z0, stage_z(j - 1)],
    [driven_outer_r, stage_z(j - 1), stage_z(j - 1) + fw],
    [spacer_r, stage_z(j - 1) + fw, stage_z(j)],
    [pinion_outer_r, stage_z(j), stage_z(j) + fw],
    [standoff_d / 2, stage_z(j) + fw, plate_z1]
];

// Openings in the middle section.
// Shafts 1 .. n-2: open for everything at or above the section, so it can be
// lowered over those meshed gears. The last intermediate shaft only needs a
// spacer hole: its gears sit above and are added afterwards.
module middle_cutouts() {
    for (j = [1 : stage_count - 1]) {
        p = shaft_pos(j);  // p: XY position of shaft j
        features = shaft_features(j);  // features: rotating parts on shaft j
        for (f = j == stage_count - 1 ? [features[0]] : features)
            if (f[2] + middle_clr > mid_z0) {
                // Stop inside the section or go right through, never at its top face.
                top = f[2] + middle_clr < mid_z1 - 0.3
                          ? f[2] + middle_clr
                          : mid_z1 + lip_h + 1;
                translate([p.x, p.y, mid_z0 - 1])
                    cylinder(r = f[0] + middle_clr, h = top - mid_z0 + 1, $fn = 180);
            }
    }
}

// Holds the bearing for the bottom of the output shaft. Print as modeled.
module case_middle() {
    case_checks();
    difference() {
        union() {
            disc(case_r_out, mid_z0, mid_z1);
            lip(mid_z1);
        }
        lip_recess(mid_z0);
        middle_cutouts();
        if (lighten_middle) middle_windows();
        bearing_pocket(stage_count, mid_z1, -1, pocket_floor, false);
        bolt_holes();
    }
}

module case_top() {
    case_checks();
    difference() {
        union() {
            sides(mid_z1, plate_z1 + join_ovl);
            disc(case_r_out, plate_z1, case_z1);
        }
        if (lighten_ends)
            floor_cavities(plate_z1 - join_ovl, end_t - skin_t + join_ovl, false);
        lip_recess(mid_z1);
        // The output shaft passes through.
        for (j = [1 : stage_count])
            bearing_pocket(j, plate_z1, 1, end_t - bearing_w, j == stage_count);
        bolt_holes();
        hub_access(stage_count, stage_z(stage_count - 1) - hub_h);
        // Screw head counterbores.
        for (k = [0 : stage_count - 1])
            rotate(bolt_angle(k))
                translate([bolt_r, 0, case_z1 - case_head_recess])
                    cylinder(d = case_cbore_d, h = case_head_recess + 1);
    }
}

// Driver holes from outside the case to the screw heads of the clamp hub on
// shaft (bottom of the hub at z). They follow the hub screws, which face away
// from the arc center.
module hub_access(shaft, z) {
    if (hub_access_holes) {
        p = shaft_pos(shaft);  // p: XY position of the hub
        for (x = [-screw_x, screw_x], k = [0 : screw_rows - 1])
            translate([p.x, p.y, z + screw_z(k)]) rotate(hub_angle(shaft))
                translate([x, -seat_y, 0]) rotate([90, 0, 0])
                    cylinder(d = hub_access_hole_d, h = 2 * case_r_out, $fn = 48);
    }
}

// ---------------- Gearbox mount ----------------
mount_len    = mount_clamp_len > 0 ? mount_clamp_len : case_h - 20;  // mount_len: Ring length in use, mm
mount_y      = mount_clamp_len > 0 ? mount_y0 : (case_h - mount_len) / 2;  // mount_y: Distance from the motor face of the case to the ring in use, mm
mount_r_in   = case_r_out + mount_fit_clr;  // mount_r_in: Ring bore radius, mm
mount_r_out  = mount_r_in + mount_wall;  // mount_r_out: Ring outside radius, mm
// Output shaft position: arc_radius from the case center, in mount_shaft_dir.
mount_center_z = mount_shaft_h - arc_radius * sin(mount_shaft_dir);  // mount_center_z: Height of the case axis above the board, mm
mount_ear_w  = 2 * mount_ear_t + mount_slot_w;  // mount_ear_w: Width across both clamp ears, mm
mount_bolt_z = mount_center_z + mount_r_out + mount_bolt_z_off;  // mount_bolt_z: Height of the clamp bolts, mm
mount_base_w = 2 * (mount_r_out + mount_flange);  // mount_base_w: Base plate width, mm
// Turns the case about its axis so the output shaft points along mount_shaft_dir.
mount_spin   = 90 - mount_shaft_dir;  // mount_spin: Case rotation about its own axis in the mount, degrees

module mount_checks() {
    assert(mount_center_z - mount_r_out >= mount_base_t + 2,
           "Mount ring hits the base; raise mount_shaft_h or reduce mount_wall");
    assert(mount_bolt_z - mount_bolt_d / 2 > mount_center_z + mount_r_out,
           "Mount clamp bolts cut into the ring; increase mount_bolt_z_off");
    assert(mount_bolt_z + mount_head_d / 2 < mount_center_z + mount_r_out + mount_ear_above - 1,
           "Mount bolt head breaks out of the ear top; increase mount_ear_above");
    assert(mount_y >= 0 && mount_y + mount_len <= case_h,
           "Mount ring runs past the end of the case; reduce mount_clamp_len or mount_y0");
    assert(mount_shaft_h - arc_radius * sin(mount_shaft_dir) > 0, "Check mount_shaft_h");
}


// Built with the board at z = 0 and the ring from y = 0 to mount_len.
module mount() {
    mount_checks();
    rc = mount_center_z;  // rc: case axis height
    difference() {
        union() {
            // Base plate.
            translate([-mount_base_w / 2, 0, 0])
                cube([mount_base_w, mount_len, mount_base_t]);

            if (mount_lighten) {
                // Side walls and a center rib, all running the full length,
                // so the spaces between them print as open vertical tunnels.
                for (x = [-mount_r_out, mount_r_out - mount_web, -mount_web / 2])
                    translate([x, 0, 0]) cube([mount_web, mount_len, rc]);
            } else
                // Solid pedestal with a lightening tunnel.
                difference() {
                    translate([-mount_r_out, 0, 0]) cube([2 * mount_r_out, mount_len, rc]);
                    translate([-(mount_r_out - mount_web), -1, mount_base_t])
                        cube([2 * (mount_r_out - mount_web), mount_len + 2,
                              rc - mount_r_out - mount_base_t]);
                }

            // Ring.
            translate([0, 0, rc]) rotate([-90, 0, 0])
                cylinder(r = mount_r_out, h = mount_len, $fn = 180);

            // Clamp ears.
            translate([-mount_ear_w / 2, 0, rc + mount_r_in - 2])
                cube([mount_ear_w, mount_len, mount_r_out - mount_r_in + 2 + mount_ear_above]);
        }

        // Bore.
        translate([0, -1, rc]) rotate([-90, 0, 0])
            cylinder(r = mount_r_in, h = mount_len + 2, $fn = 180);

        if (mount_lighten) mount_windows();

        // Clamp slot.
        translate([-mount_slot_w / 2, -1, rc])
            cube([mount_slot_w, mount_len + 2, mount_r_out + mount_ear_above + 1]);

        // M5 clamp bolts: head counterbore on -X, nut trap on +X.
        for (yb = [mount_bolt_inset, mount_len - mount_bolt_inset])
            translate([0, yb, mount_bolt_z]) {
                rotate([0, 90, 0])
                    cylinder(d = mount_bolt_d, h = mount_ear_w + 2, center = true, $fn = 32);
                translate([-mount_ear_w / 2 - 1, 0, 0]) rotate([0, 90, 0])
                    cylinder(d = mount_head_d, h = mount_head_h + 1, $fn = 32);
                translate([mount_ear_w / 2 - mount_nut_h, 0, 0]) rotate([0, 90, 0])
                    cylinder(d = mount_nut_af / cos(30), h = mount_nut_h + 1, $fn = 6);
            }

        // Countersunk wood screws.
        for (sx = [-1, 1], sy = [mount_wood_inset, mount_len - mount_wood_inset])
            translate([sx * (mount_r_out + mount_flange / 2), sy, 0]) {
                down(1) cylinder(d = mount_wood_d, h = mount_base_t + 2, $fn = 24);
                translate([0, 0, mount_base_t - (mount_wood_head - mount_wood_d) / 2])
                    cylinder(d1 = mount_wood_d, d2 = mount_wood_head,
                             h = (mount_wood_head - mount_wood_d) / 2 + 0.01, $fn = 32);
                up(mount_base_t) cylinder(d = mount_wood_head, h = 1, $fn = 32);
            }
            

    }
}

// Diamond windows in a diagonal grid (two square grids offset by half a
// pitch), filling the rectangle x0..x1, y0..y1 and cut h deep along Z. Every
// edge is at 45 degrees, so they print without supports in any upright
// orientation. a is the half-diagonal of each diamond; mount_rib is left
// between neighbors, measured square to their edges.
module diagrid(x0, x1, y0, y1, a, h) {
    p = 2 * a + mount_rib * sqrt(2);      // Pitch of each square grid
    nx = floor((x1 - x0 - 2 * a) / p * 2);  // Half-pitch steps that fit
    ny = floor((y1 - y0 - 2 * a) / p * 2);
    if (a >= 2.5 && nx >= 0 && ny >= 0)
        translate([(x0 + x1 - nx * p / 2) / 2, (y0 + y1 - ny * p / 2) / 2, 0])
            for (i = [0 : nx], j = [0 : ny])
                if ((i + j) % 2 == 0)
                    translate([i * p / 2, j * p / 2, 0])
                        linear_extrude(height = h, center = true)
                            polygon([[a, 0], [0, a], [-a, 0], [0, -a]]);
}

// The largest window half-diagonal up to mount_window / 2 that fits a span.
function window_a(span) = min(mount_window / 2, span / 2);

// Windows in the side walls and the base plate.
module mount_windows() {
    rc = mount_center_z;
    y0 = mount_rib;
    y1 = mount_len - mount_rib;
    // Side walls: from above the base to where the wall meets the ring.
    wz0 = mount_base_t + mount_rib;
    wz1 = rc - sqrt(pow(mount_r_in, 2) - pow(mount_r_out - mount_web, 2)) - mount_rib;
    for (sx = [-1, 1])
        translate([sx * (mount_r_out - mount_web / 2), 0, 0])
            multmatrix([[0, 0, 1, 0], [0, 1, 0, 0], [1, 0, 0, 0]])  // X <-> Z
                diagrid(wz0, wz1, y0, y1, window_a(wz1 - wz0), mount_web + 2);
    // Base plate, between each side wall and the center rib.
    bx0 = mount_web / 2 + mount_rib;
    bx1 = mount_r_out - mount_web - mount_rib;
    for (m = [0, 1]) mirror([m, 0, 0])
        translate([0, 0, mount_base_t / 2])
            diagrid(bx0, bx1, y0, y1, window_a(bx1 - bx0), mount_base_t + 2);
    // Flanges, between the wood screws.
    fy0 = mount_wood_inset + mount_wood_head / 2 + mount_rib;
    fx0 = mount_r_out + mount_rib;
    fx1 = mount_r_out + mount_flange - mount_rib;
    for (m = [0, 1]) mirror([m, 0, 0])
        translate([0, 0, mount_base_t / 2])
            diagrid(fx0, fx1, fy0, mount_len - fy0, window_a(fx1 - fx0), mount_base_t + 2);
}

// Places gearbox geometry (built in gearbox coordinates) in the mount.
module in_mount() {
    translate([0, -mount_y, mount_center_z]) rotate([-90, 0, 0])
        rotate(mount_spin) translate([0, 0, -case_z0]) children();
}

module mount_assembly() {
    color("SteelBlue") mount();
    in_mount() {
        gear_train();
        color([0.7, 0.7, 0.7, 0.35]) { case_bottom(); case_middle(); case_top(); }
        // Output shaft.
        color("silver") translate([shaft_pos(stage_count).x, shaft_pos(stage_count).y, mid_z1 - bearing_w])
            cylinder(d = shaft_d, h = case_z1 - mid_z1 + bearing_w + 25);
    }
    // Board.
    %translate([-mount_base_w / 2 - 20, -mount_y - 20, -18])
        cube([mount_base_w + 40, case_h + 40, 18]);
}

// Stands on one end so the bore is vertical and needs no supports.
module print_mount() { rotate([90, 0, 0]) mount(); }

// ---------------- Fit test pieces ----------------
// Small pieces built from the same modules and settings as the real parts.
test_h = 12;                  // test_h: Height of the screw test block, mm
test_arc = 25;                // test_arc: Angle of the case lip test segments, degrees

// A short slice of the case wall, moved near the origin.
module test_segment() {
    translate([-case_r_in - case_wall / 2, 0, 0])
        intersection() {
            children();
            translate([0, 0, -1])
                linear_extrude(height = 10)
                    polygon([[0, 0],
                             2 * case_r_out * [cos(test_arc / 2), -sin(test_arc / 2)],
                             2 * case_r_out * [cos(test_arc / 2), sin(test_arc / 2)]]);
        }
}

module test_part() {
    // 1. Case end: bearing pocket (top), shaft hole, seal pocket (on the bed).
    difference() {
        cylinder(d = pocket_d + 2 * case_wall, h = end_t, $fn = 180);
        pocket_at([0, 0], end_t, -1, end_t - bearing_w, true);
    }

    // 2. Gear bores: round on the left, D on the right.
    translate([0, -30, 0])
        difference() {
            translate([-18, -9, 0]) cube([36, 18, 8]);
            translate([-9, 0, -1]) shaft_bore(10);
            translate([9, 0, -1]) shaft_bore(10, input_d_flat);
        }

    // 3. Clamp hub: the half that is on the gear, and the loose cap.
    translate([35, 8, 0]) hub_half(-1, in_flat);
    translate([62, 8, 0]) print_cap(in_flat);

    // 4. Screw holes, left to right: M3 self-tap with nut pocket underneath,
    //    M3 clearance with head counterbore, M5 motor screw with counterbore.
    translate([50, -30, 0])
        difference() {
            translate([-21, -9, 0]) cube([42, 18, test_h]);
            translate([-14, 0, -1]) cylinder(d = case_tap_d, h = test_h + 2);
            if (case_nut_recess > 0)
                translate([-14, 0, -1])
                    cylinder(d = (nut_af + nut_clr) / cos(30),
                             h = case_nut_recess + 1, $fn = 6);
            translate([-3, 0, -1]) cylinder(d = case_screw_d, h = test_h + 2);
            translate([-3, 0, test_h - 3.5]) cylinder(d = case_cbore_d, h = 5);
            translate([11, 0, -1]) cylinder(d = motor_hole_d, h = test_h + 2);
            translate([11, 0, motor_seat_t]) cylinder(d = motor_cbore_d, h = test_h);
        }

    // 5. Case joint: lip segment and matching recess segment.
    translate([86, 8, 0]) test_segment() union() { wall(0, 4); lip(4); }
    translate([100, 8, 0]) test_segment() difference() { wall(0, 4); lip_recess(0); }
}

// ---------------- Case print layout ----------------
case_print_gap = 5;           // case_print_gap: Space between case parts in the "case" layout, mm
bed_size       = 325;         // bed_size: Print bed width and depth, mm; the "case" layout warns if it does not fit

// The three parts sit in a triangle, evenly spaced around a circle.
case_ring_r = (case_od + case_print_gap) / sqrt(3);  // case_ring_r: Layout center to each case part center, mm
case_layout_w = sqrt(3) * case_ring_r + case_od;  // case_layout_w: Width of the "case" layout, mm
case_layout_d = 1.5 * case_ring_r + case_od;  // case_layout_d: Depth of the "case" layout, mm

// Center of case part k (0 = bottom, 1 = middle, 2 = top), with the whole
// layout centered on the origin.
function case_layout_pos(k) =
    case_ring_r * [cos(90 + 120 * k), sin(90 + 120 * k)] - [0, case_ring_r / 4];

// Each case part in its printing orientation, sitting on z = 0.
module print_case_bottom() { translate([0, 0, -case_z0]) case_bottom(); }
module print_case_middle() { translate([0, 0, -mid_z0]) case_middle(); }
// Flipped to print upside down, outer face on the bed.
module print_case_top() { translate([0, 0, case_z1]) rotate([180, 0, 0]) case_top(); }

module case_layout() {
    echo(str("Case layout footprint: ", case_layout_w, " x ", case_layout_d, " mm"));
    if (max(case_layout_w, case_layout_d) > bed_size)
        echo(str("WARNING: case layout is larger than the ", bed_size,
                 " mm bed; print the parts one at a time"));
    translate(case_layout_pos(0)) print_case_bottom();
    translate(case_layout_pos(1)) print_case_middle();
    translate(case_layout_pos(2)) print_case_top();
}

// ---------------- Print layout ----------------
// Output gear on the bed, flipped so the printed hub or the metal hub
// pocket faces up.
module print_output_gear() {
        translate([0, 0, stage_z(stage_count - 1) + fw]) rotate([180, 0, 0])
            translate([-shaft_pos(stage_count).x, -shaft_pos(stage_count).y, 0])
                output_gear();
}

// Back row: bottom spacers (shortest is a thin washer).
// Middle row: compound gears, large gear on the bed.
// Front row: input pinion and output gear with hubs up, plus both caps
// lying on their split faces.
module print_layout() {
    cell = 2 * max(pinion_outer_r, driven_outer_r, hub_r) + 5;  // cell: spacing of parts on the print bed, mm

    for (j = [1 : stage_count - 1]) {
        p = shaft_pos(j);  // p: XY position of shaft j
        translate([(j - 1) * cell, cell, 0])
            translate([-p.x, -p.y, -stage_z(j - 1)]) compound_gear(j);
        translate([(j - 1) * cell, 2 * cell, 0])
            translate([-p.x, -p.y, -(plate_z0 + end_play / 2)]) bottom_spacer(j);
    }

    // Input pinion.
    translate([0, 0, 0])
        translate([-shaft_pos(0).x, -shaft_pos(0).y, 0]) input_gear();

    // Output gear.
    translate([cell, 0, 0]) print_output_gear();

    // Caps: input, then output, split face down.
    for (k = [0 : output_metal_hub ? 0 : 1])
        translate([2 * cell + k * (2 * hub_r + 4), 0, 0])
            print_cap(k == 0 ? in_flat : out_flat);
}

// ---------------- Output ----------------
total_ratio = pow(driven_teeth / pinion_teeth, stage_count);  // total_ratio: Overall gear reduction (input turns per output turn)

echo(str("Stages: ", stage_count));
echo(str("Shafts: ", stage_count + 1));
echo(str("Center distance per stage: ", cd, " mm"));
echo(str("Arc radius: ", arc_radius, " mm"));
echo(str("Total reduction: ", total_ratio, " : 1"));

// Lewis tooth bending estimate for the last stage, which carries the most
// torque. Both gears in a mesh share the same tooth force, so the one with the
// smaller form factor sets the limit. Helical teeth use the virtual tooth
// count teeth / cos(ha)^3. Form factors are for 20 degree full depth teeth,
// load at the tip (Shigley, Table 14-2); assumes one tooth carries the load,
// which the herringbone overlap makes conservative. Shock loads, print error
// and heat lower the real limit.
lewis_table = [[12, 0.245], [13, 0.261], [14, 0.277], [15, 0.290], [16, 0.296],
               [17, 0.303], [18, 0.309], [19, 0.314], [20, 0.322], [21, 0.328],
               [22, 0.331], [24, 0.337], [26, 0.346], [28, 0.353], [30, 0.359],
               [34, 0.371], [38, 0.384], [43, 0.397], [50, 0.409], [60, 0.422],
               [75, 0.435], [100, 0.447], [150, 0.460], [300, 0.472], [400, 0.480],
               [100000, 0.485]];
function lewis_y(teeth) = lookup(teeth / pow(cos(ha), 3), lewis_table);
tooth_y = min(lewis_y(pinion_teeth), lewis_y(driven_teeth));  // tooth_y: Lewis form factor of the weaker gear in a mesh
tooth_force_per_mpa = fw * m * tooth_y;  // tooth_force_per_mpa: Tooth force per MPa of root stress, N
output_pitch_r = m * driven_teeth / (2 * cos(ha));  // output_pitch_r: Pitch radius of the output gear, mm
function output_torque(stress) = stress * tooth_force_per_mpa * output_pitch_r / 1000;  // N m
nm_to_ftlb = 0.737562;        // nm_to_ftlb: Foot-pounds per newton metre
function r2(x) = round(x * 100) / 100;  // Rounds to 2 decimal places
// Torque t in N m as "x N m (y ft-lb)"
function nm_ftlb(t) = str(r2(t), " N m (", r2(t * nm_to_ftlb), " ft-lb)");
echo(str("Estimated output torque (Lewis, teeth only, collars assumed not to slip): break ",
         nm_ftlb(output_torque(mat_tensile)), " to ", nm_ftlb(output_torque(mat_flexural)),
         ", continuous ", nm_ftlb(output_torque(mat_tensile / mat_safety))));
echo(str("Same at the motor shaft: break ",
         nm_ftlb(output_torque(mat_tensile) / total_ratio), " to ",
         nm_ftlb(output_torque(mat_flexural) / total_ratio), ", continuous ",
         nm_ftlb(output_torque(mat_tensile / mat_safety) / total_ratio)));
echo(str("Hub height: ", hub_h, " mm"));
echo(str("Space between hubs: ", bearing_space, " mm"));
echo(str("Gaps between stages: ",
         [for (i = [1 : stage_count - 1]) stage_z(i) - stage_z(i - 1) - fw], " mm"));
echo(str("Height over gears: ", stage_z(stage_count - 1) + fw, " mm"));
echo(str("Distance between inside faces of case ends: ", plate_z1 - plate_z0, " mm"));
echo(str("Case outside diameter: ", case_od, " mm, height: ", case_h, " mm"));
echo(str("Idler shaft length the case is built for: ",
         plate_z1 - plate_z0 + 2 * bearing_w, " mm (shortest possible: ",
         shaft_length_min, " mm)"));
echo(str("Output shaft length to the outside of the case top: ",
         case_z1 - (mid_z1 - bearing_w), " mm"));
for (j = [1 : stage_count - 1])
    echo(str("Shaft ", j, " bottom spacer: ",
             stage_z(j - 1) - plate_z0 - end_play / 2, " mm, top spacer: ",
             plate_z1 - end_play / 2 - stage_z(j) - fw, " mm"));
echo(str("Actual side wall thickness: ", case_r_out - case_r_in, " mm"));
echo(str("Bottom floor thickness: ", bottom_t, " mm"));
if (motor_hole_count > 0)
    echo(str("Motor screw counterbores ",
             motor_overlap ? "overlap a bearing pocket: heads sit below the bearings, "
                           : "clear the bearing pockets: ",
             "counterbore depth ", motor_cbore_depth, " mm"));
if (motor_reach_r > gear_reach_r)
    echo(str("Case enlarged to fit the motor holes: diameter +",
             2 * (motor_reach_r - gear_reach_r), " mm"));
if (motor_hole_count > 0)
    echo(str("Motor screws: ", motor_hole_count, " x M5, length = ", bottom_t - motor_cbore_depth,
             " mm + thread depth in the motor"));
echo(str("Motor shaft length from mounting face: ", input_hub_z - case_z0,
         " mm to reach the input pinion hub, ", input_hub_z + hub_h - case_z0,
         " mm to fill it"));
echo(str("Hub screws per side: ", screw_rows));
if (output_metal_hub)
    echo(str("Metal output hub: flange and screw head pocket ", mhub_pocket,
             " mm deep in the bottom of the output gear, ", mhub_thread, " mm of gear to thread into; ",
             mhub_bolts, " x M", mhub_screw_m, "x", mhub_screw, mhub_flat_head ? " flat head" : "",
             " screws (heads ", mhub_head_h, " mm below the flange); boss reaches ",
             mhub_below, " mm below the gear, grub screws ", mhub_grub_below, " mm below it"));
echo(str("Hub hardware: ", 4 * screw_rows, " x M3x8 socket head screws and nuts"));
echo(str("Longest case screw that will not stick out: ", case_screw_max,
         " mm under the head; longest 5 mm size: M3x", case_screw_std));
echo(str("Thread length in the bottom case with M3x", case_screw_std, ": ",
         case_screw_std - case_grip, " mm"));
echo(str("Case hardware: ", stage_count, " x M3 socket head screws, ",
         2 * stage_count + 1, " x 608 bearings"));
echo(str("Mount: output shaft ", mount_shaft_h, " mm above the board, case axis ",
         mount_center_z, " mm, ring bore ", 2 * mount_r_in, " mm, base ",
         mount_base_w, " x ", mount_len, " mm"));
echo(str("Largest bearing OD clear of the nearby driven gear (0.5 mm gap): ",
         2 * (cd - driven_outer_r - 0.5), " mm"));

if (part == "assembly") {
    gear_train();
    if (show_case)
        color([0.7, 0.7, 0.7, 0.25]) {
            case_bottom();
            case_middle();
            case_top();
        }
}
else if (part == "print")
    print_layout();
else if (part == "test")
    test_part();
else if (part == "case")
    case_layout();
else if (part == "case_bottom")
    print_case_bottom();
else if (part == "case_middle")
    print_case_middle();
else if (part == "case_top")
    print_case_top();
else if (part == "output_gear")
    print_output_gear();
else if (part == "mount")
    print_mount();
else if (part == "mount_assembly")
    mount_assembly();
else
    assert(false, "Unknown part name");
