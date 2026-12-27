// KNOWN-RIGHT VARIANT (must pass): corner-origin coordinates rotated 90 deg in XY
// SPDX-License-Identifier: CERN-OHL-P-2.0

$fn = 96;

rotate([0, 0, 90]) translate([34, 34, 0]) difference() {
    translate([-34, -34, 0]) cube([68, 72, 26]);
    translate([0, 0, 6]) cylinder(d = 52, h = 21, $fn = 128);
    translate([-26, 0, 10]) cube([6.6, 40, 17]);
    translate([19.4, 0, 10]) cube([6.6, 40, 17]);
    translate([0, 0, -1]) cylinder(d = 23, h = 8);
    for (sx = [-1, 1], sy = [-1, 1])
        translate([sx * 15.5, sy * 15.5, -1]) cylinder(d = 3.4, h = 8, $fn = 48);
    for (p = [[-30, -28], [30, -28], [-30, 32], [30, 32]])
        translate([p.x, p.y, 12]) cylinder(d = 3.4, h = 15, $fn = 48);
}
