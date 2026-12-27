// KNOWN-RIGHT VARIANT (must pass): built via 2-D linear_extrude profiles for the base, lug and barrel
// SPDX-License-Identifier: CERN-OHL-P-2.0

$fn = 96;
eps = 0.01;
nut_r = (7.2 / 2) / cos(30);

module stadium_2d(w, len) {
    hull() {
        translate([-(len - w) / 2, 0]) circle(d = w);
        translate([(len - w) / 2, 0]) circle(d = w);
    }
}

difference() {
    union() {
        linear_extrude(6) difference() {
            square([60, 28], center = true);
            translate([-21, 0]) stadium_2d(6.4, 10);
            translate([21, 0]) stadium_2d(6.4, 10);
        }
        linear_extrude(36) translate([-9, 0]) square([18, 24]);
        linear_extrude(44) circle(d = 24);
    }
    translate([0, 0, -1]) linear_extrude(7 + eps) circle(d = 6.4, $fn = 64);
    translate([0, 0, 6]) linear_extrude(39) circle(d = 13.1);
    translate([0, 0, 10]) linear_extrude(35) translate([-1.2, 0]) square([2.4, 26]);
    // horizontal M4 clamping bore, +X counterbore, and -X hex nut pocket
    translate([-10, 18, 26]) rotate([0, 90, 0]) linear_extrude(20) circle(d = 4.4, $fn = 48);
    translate([5, 18, 26]) rotate([0, 90, 0]) linear_extrude(5) circle(d = 7.6, $fn = 64);
    translate([-10, 18, 26]) rotate([0, 90, 0]) rotate([0, 0, 30]) linear_extrude(4.5) circle(r = nut_r, $fn = 6);
}
