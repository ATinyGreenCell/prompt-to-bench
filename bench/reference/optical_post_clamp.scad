// Optical breadboard post-holder clamp for a 12.7 mm (1/2 in) optical post
// Category: hardware. Base flange with two M6 breadboard mounting slots, vertical
// split-flexure post barrel with stepped coaxial bore, and horizontal M4 clamping
// lug with an ISO 4762 socket-head counterbore on +X and an ISO 4032 hex nut pocket
// on -X (flats parallel to the print bed).
// Print: PETG or PLA, base flat on the bed (z = 0), 0.2 mm layers, 4 perimeters,
// no supports required.
// SPDX-License-Identifier: CERN-OHL-P-2.0

/* [Base flange] */
// outer base footprint X, Y, Z
base = [60, 28, 6];
// M6 breadboard mounting slot width (Y) and total length (X)
slot_w = 6.4; // 0.1
slot_len = 10; // 0.1
// X centre offset of the two mounting slots
slot_x = 21; // 0.1

/* [Post barrel] */
// outer diameter and total height of the vertical post barrel
barrel_od = 24; // 0.1
barrel_h = 44; // 0.1
// upper bore diameter for a 12.7 mm (1/2 in) optical post
post_bore_d = 13.1; // 0.1
// lower M6 clearance through-hole in the 6 mm floor
bottom_bore_d = 6.4; // 0.1

/* [Clamping lug and split] */
// clamping lug X width, +Y extent from origin, and Z height
lug_w = 18; // 0.1
lug_y = 24; // 0.1
lug_h = 36; // 0.1
// vertical flexure split slot width (X) and bottom height (Z)
split_w = 2.4; // 0.1
split_z = 10; // 0.1

/* [M4 clamping hardware] */
// horizontal clamping screw axis Y and Z coordinates
clamp_y = 18; // 0.1
clamp_z = 26; // 0.1
// M4 clearance bore diameter through both jaws
clamp_d = 4.4; // 0.1
// M4 socket-head cap screw counterbore diameter and depth (+X jaw)
cbore_d = 7.6; // 0.1
cbore_depth = 4.0; // 0.1
// M4 hex nut pocket across-flats width and depth (-X jaw)
nut_af = 7.2; // 0.1
nut_depth = 3.5; // 0.1

/* [Hidden] */
eps = 0.01;
slot_span = slot_len - slot_w;
nut_circ_d = nut_af / cos(30);

module stadium_slot(w, len, h) {
    hull() {
        for (sx = [-1, 1])
            translate([sx * (len - w) / 2, 0, 0])
                cylinder(d = w, h = h, $fn = 48);
    }
}

difference() {
    union() {
        translate([-base.x / 2, -base.y / 2, 0]) cube(base);
        cylinder(d = barrel_od, h = barrel_h, $fn = 96);
        translate([-lug_w / 2, 0, 0]) cube([lug_w, lug_y, lug_h]);
    }
    // central stepped coaxial bore
    translate([0, 0, -1]) cylinder(d = bottom_bore_d, h = base.z + 1 + eps, $fn = 64);
    translate([0, 0, base.z]) cylinder(d = post_bore_d, h = barrel_h - base.z + 1, $fn = 96);
    // two M6 stadium breadboard mounting slots
    for (sx = [-1, 1])
        translate([sx * slot_x, 0, -1])
            stadium_slot(slot_w, slot_len, base.z + 2);
    // vertical flexure split slot on +Y from z = split_z to the top
    translate([-split_w / 2, 0, split_z])
        cube([split_w, lug_y + 2, barrel_h - split_z + 2]);
    // horizontal M4 clamping bore through both jaws
    translate([-lug_w / 2 - 1, clamp_y, clamp_z])
        rotate([0, 90, 0])
            cylinder(d = clamp_d, h = lug_w + 2, $fn = 48);
    // cylindrical M4 socket-head counterbore on +X jaw
    translate([lug_w / 2 - cbore_depth, clamp_y, clamp_z])
        rotate([0, 90, 0])
            cylinder(d = cbore_d, h = cbore_depth + 1, $fn = 64);
    // hexagonal M4 nut pocket on -X jaw (two opposite flats horizontal, parallel to XY bed)
    translate([-lug_w / 2 - 1, clamp_y, clamp_z])
        rotate([0, 90, 0])
            rotate([0, 0, 30])
                cylinder(d = nut_circ_d, h = nut_depth + 1, $fn = 6);
}
