// KNOWN-RIGHT VARIANT (must pass): 2-D linear_extrude positive block minus 2-D linear_extrude cavities
// SPDX-License-Identifier: CERN-OHL-P-2.0

$fn = 96;

module outer_2d() {
    translate([-34, -34]) square([68, 72]);
}

module motor_holes_2d() {
    circle(d = 23);
    for (sx = [-1, 1], sy = [-1, 1])
        translate([sx * 15.5, sy * 15.5]) circle(d = 3.4, $fn = 48);
}

module cover_holes_2d() {
    for (p = [[-30, -28], [30, -28], [-30, 32], [30, 32]])
        translate(p) circle(d = 3.4, $fn = 48);
}

module channels_2d() {
    translate([-26, 0]) square([6.6, 40]);
    translate([19.4, 0]) square([6.6, 40]);
}

difference() {
    linear_extrude(26) outer_2d();
    translate([0, 0, -1]) linear_extrude(8) motor_holes_2d();
    translate([0, 0, 6]) linear_extrude(21) circle(d = 52, $fn = 128);
    translate([0, 0, 10]) linear_extrude(17) channels_2d();
    translate([0, 0, 12]) linear_extrude(15) cover_holes_2d();
}
