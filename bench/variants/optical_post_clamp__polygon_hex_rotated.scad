// KNOWN-RIGHT VARIANT (must pass): explicit 6-vertex polygon hex pocket, rotated 90 deg and shifted off origin
// SPDX-License-Identifier: CERN-OHL-P-2.0

$fn = 96;
eps = 0.01;
af = 7.2;
rc = (af / 2) / cos(30);

module hex_pocket_3d(depth) {
    // in YZ plane: pointed corners at +-Y (rc), flat faces at +-Z (af/2)
    pts = [for (i = [0 : 5]) [rc * cos(60 * i), rc * sin(60 * i)]];
    rotate([90, 0, 90]) linear_extrude(depth) polygon(pts);
}

translate([35, -20, 0]) rotate([0, 0, 90]) difference() {
    union() {
        translate([-30, -14, 0]) cube([60, 28, 6]);
        cylinder(d = 24, h = 44);
        translate([-9, 0, 0]) cube([18, 24, 36]);
    }
    translate([0, 0, -1]) cylinder(d = 6.4, h = 7 + eps, $fn = 64);
    translate([0, 0, 6]) cylinder(d = 13.1, h = 39);
    for (sx = [-1, 1]) {
        translate([sx * 21, 0, -1]) linear_extrude(8) {
            translate([-1.8, -3.2]) square([3.6, 6.4]);
            translate([-1.8, 0]) circle(d = 6.4, $fn = 48);
            translate([1.8, 0]) circle(d = 6.4, $fn = 48);
        }
    }
    translate([-1.2, 0, 10]) cube([2.4, 26, 36]);
    translate([-10, 18, 26]) rotate([0, 90, 0]) cylinder(d = 4.4, h = 20, $fn = 48);
    translate([5, 18, 26]) rotate([0, 90, 0]) cylinder(d = 7.6, h = 5, $fn = 64);
    translate([-10, 18, 26]) hex_pocket_3d(4.5);
}
