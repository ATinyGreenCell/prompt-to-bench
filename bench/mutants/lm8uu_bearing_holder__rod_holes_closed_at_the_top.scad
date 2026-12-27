// KNOWN-WRONG PART (must fail): the end walls have round 8.6 mm holes instead of notches, so the bearing cannot be
// laid in with the rod already in it
// Holder for an LM8UU linear ball bearing on an 8 mm rod (syringe pumps, small stages)
// Category: hardware. The bearing is laid in from above with the rod already through it. The two
// end walls hold it endways and a cable tie (up to 4.8 mm wide) through the tunnel straps it down.
// The two M3 cap screws sit under the bearing, so fasten the block first and then add the bearing.
// Print: PLA or PETG, base on the bed as modelled, 0.2 mm layers, no supports (the tunnel roof is a
// 5.5 mm bridge).
// SPDX-License-Identifier: CERN-OHL-P-2.0

/* [Block] */
// X (along the rod), Y (width), Z (height)
block = [31, 24, 20];
// height of the rod axis above the base
axis_z = 15;

/* [Bearing and rod] */
// pocket length, for the 24 mm long bearing
pocket_l = 24.6; // 0.1
// pocket diameter and width, for the 15 mm bearing
pocket_d = 15.4; // 0.1
// rod notch diameter and width: clears the 8 mm rod, holds the 15 mm bearing
notch_d = 8.6; // 0.1

/* [Cable tie] */
// tunnel width (X) and height (Z)
tie = [5.5, 3]; // 0.1
// material between the tunnel and the lowest point of the pocket
tie_roof = 2;

/* [Screws] */
// the two M3 screws sit at x = -screw_x and +screw_x, y = 0
screw_x = 8;
// M3 clearance
screw_d = 3.4; // 0.1
// counterbore for the 5.5 mm head
head_d = 6.5; // 0.1
// counterbore floor above the base
head_z = 3.5; // 0.1

/* [Hidden] */
eps = 0.01;
head_h = 3;                                 // M3 cap screw head (ISO 4762)
pocket_z = axis_z - pocket_d / 2;           // lowest point of the pocket
tie_z = pocket_z - tie_roof - tie.y;        // floor of the tunnel

// half round about the rod axis at the bottom, straight up and open from the axis on
module trough(d, l) {
    translate([0, 0, axis_z]) rotate([0, 90, 0]) cylinder(d = d, h = l, center = true, $fn = 96);
    translate([-l / 2, -d / 2, axis_z]) cube([l, d, block.z]);
}

difference() {
    translate([-block.x / 2, -block.y / 2, 0]) cube(block);
    trough(pocket_d, pocket_l);
    translate([0, 0, axis_z]) rotate([0, 90, 0]) cylinder(d = notch_d, h = block.x + 2, center = true, $fn = 96);
    translate([-tie.x / 2, -block.y / 2 - 1, tie_z]) cube([tie.x, block.y + 2, tie.y]);
    for (x = [-screw_x, screw_x]) translate([x, 0, 0]) {
        translate([0, 0, -1]) cylinder(d = screw_d, h = head_z + 1 + eps, $fn = 48);
        translate([0, 0, head_z]) cylinder(d = head_d, h = axis_z - head_z, $fn = 64);
    }
}
