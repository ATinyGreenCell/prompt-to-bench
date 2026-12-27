// KNOWN-RIGHT VARIANT (must pass): hull-built trapezoids, rotated 90 deg and shifted off origin
// SPDX-License-Identifier: CERN-OHL-P-2.0

$fn = 64;
eps = 0.01;

translate([-15, 25, 0]) rotate([0, 0, 90]) {
    // Male rail
    difference() {
        union() {
            translate([-40, -18, 0]) cube([80, 36, 6]);
            hull() {
                translate([-40, -8, 6 - eps]) cube([80, 16, eps]);
                translate([-40, -14, 12 - eps]) cube([80, 28, eps]);
            }
        }
        for (x = [-25, 0, 25]) {
            translate([x, 0, -1]) cylinder(d = 4.5, h = 7 + eps);
            translate([x, 0, 6]) cylinder(d = 8.0, h = 7);
        }
    }
    // Female carriage
    translate([0, 48, 0]) difference() {
        translate([-20, -20, 0]) cube([40, 40, 13]);
        hull() {
            translate([-21, -14.3, 7]) cube([42, 28.6, eps]);
            translate([-21, -8.3, 13]) cube([42, 16.6, eps]);
        }
        for (sx = [-1, 1], sy = [-1, 1])
            translate([sx * 10, sy * 6, -1]) cylinder(d = 3.4, h = 9);
        translate([0, 0, 10]) rotate([-90, 0, 0]) cylinder(d = 3.6, h = 22);
    }
}
