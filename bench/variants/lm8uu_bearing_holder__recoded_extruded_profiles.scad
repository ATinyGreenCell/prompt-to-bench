// KNOWN-RIGHT ALTERNATIVE (must pass): the same part coded independently, as end-wall and pocket profiles
// extruded along the rod, with one revolved cutter for each screw
// SPDX-License-Identifier: CERN-OHL-P-2.0
$fn = 72;
module profile(r, x0, x1)                      // cross-section of the block around an opening of radius r
    translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(x1 - x0) difference() {
        translate([-12, 0]) square([24, 20]);
        hull() for (z = [15, 30]) translate([0, z]) circle(r);
    }
difference() {
    union() {
        profile(5, -15.5, -12.3);
        profile(7.7, -12.3, 12.3);
        profile(5, 12.3, 15.5);
    }
    translate([0, 0, 3.8]) cube([5.5, 40, 3], center = true);
    for (s = [-8, 8]) translate([s, 0, 0]) rotate_extrude() polygon([[0, -1], [1.7, -1], [1.7, 3.5], [3.25, 3.5], [3.25, 12], [0, 12]]);
}
