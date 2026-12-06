// SPDX-License-Identifier: GPL-3.0-only
// Licensed under the GNU General Public License v3.0; see LICENSE.
// Configurable herringbone gearbox arranged along a circular arc.
// Requires BOSL2: https://github.com/BelfrySCAD/BOSL2
include <BOSL2/std.scad>
include <BOSL2/gears.scad>

// ---------------- Configuration ----------------
part = "assembly";            // part: What to generate: "assembly", "print" (gears), "case" (all three), "case_bottom", "case_middle", "case_top", "test"
show_case = false;             // show_case: Show the translucent case in the assembly view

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
open_sides     = true;         // open_sides: true = remove the side walls of the case top and bottom except at the screws
pillar_w       = 16;            // pillar_w: Width of each screw pillar left when open_sides is true, mm

// Angle between successive shaft centers. 360/stage_count keeps the
// input and output shafts aligned, which the hub layout depends on.
arc_step_deg = 360/stage_count;  // arc_step_deg: Angle between successive shafts around the circle, degrees

$fn = 64;                     // $fn: Number of facets used for circles

// ---------------- Validation ----------------
assert(stage_count >= 3, "stage_count must be at least 3");
assert(pinion_teeth >= 8 && driven_teeth >= 8,
       "Tooth counts must be at least 8");
assert(m > 0 && fw > 0, "Module and face width must be positive");
assert(ha > 0 && ha < 45, "ha must be between 0 and 45 degrees");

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
hub_h = max(hub_min_h,        // hub_h: Clamp hub height, mm
            hub_fits_beside ? (inner_z + gap - bearing_space - neck_h) / 2
                            : inner_z + hub_axial_clr - bearing_space - neck_h);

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
    gear(driven_teeth, shaft_pos(stage_count), stage_z(last),
         driven_helix(last), driven_phase(last), out_flat, hub_angle(stage_count));
    hub_part(stage_count, stage_z(last) - hub_h, -1, out_flat);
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
module output_cap() { hub_part(stage_count, stage_z(stage_count - 1) - hub_h, 1, out_flat); }

// ---------------- Gear train ----------------
module gear_train() {
    input_gear();
    for (j = [1 : stage_count - 1]) {
        compound_gear(j);
        color("steelblue") bottom_spacer(j);
    }
    output_gear();
    color("orange") { input_cap(); output_cap(); }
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
        // Screw head counterbores.
        for (k = [0 : stage_count - 1])
            rotate(bolt_angle(k))
                translate([bolt_r, 0, case_z1 - case_head_recess])
                    cylinder(d = case_cbore_d, h = case_head_recess + 1);
    }
}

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

    // Output gear, flipped so its hub points up.
    translate([cell, 0, 0])
        translate([0, 0, stage_z(stage_count - 1) + fw]) rotate([180, 0, 0])
            translate([-shaft_pos(stage_count).x, -shaft_pos(stage_count).y, 0])
                output_gear();

    // Caps: input, then output, split face down.
    for (k = [0, 1])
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
echo(str("Hub hardware: ", 4 * screw_rows, " x M3x8 socket head screws and nuts"));
echo(str("Longest case screw that will not stick out: ", case_screw_max,
         " mm under the head; longest 5 mm size: M3x", case_screw_std));
echo(str("Thread length in the bottom case with M3x", case_screw_std, ": ",
         case_screw_std - case_grip, " mm"));
echo(str("Case hardware: ", stage_count, " x M3 socket head screws, ",
         2 * stage_count + 1, " x 608 bearings"));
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
else
    assert(false, "Unknown part name");
