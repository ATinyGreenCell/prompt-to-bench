// KNOWN-RIGHT VARIANT (must pass): single 2-D profile extrusions for both rail and carriage
// SPDX-License-Identifier: CERN-OHL-P-2.0

$fn = 64;
eps = 0.01;

// Male rail as one single 2-D YZ profile extrusion
difference() {
    rotate([90, 0, 90]) linear_extrude(80, center = true)
        polygon([
            [-18, 0], [18, 0], [18, 6], [8, 6], [14, 12],
            [-14, 12], [-8, 6], [-18, 6]
        ]);
    for (x = [-25, 0, 25]) {
        translate([x, 0, -1]) cylinder(d = 4.5, h = 7 + eps);
        translate([x, 0, 6]) cylinder(d = 8.0, h = 7);
    }
}

// Female carriage as one single 2-D YZ profile extrusion
translate([0, 48, 0]) difference() {
    rotate([90, 0, 90]) linear_extrude(40, center = true)
        polygon([
            [-20, 0], [20, 0], [20, 13], [8.3, 13], [14.3, 7],
            [-14.3, 7], [-8.3, 13], [-20, 13]
        ]);
    for (sx = [-1, 1], sy = [-1, 1])
        translate([sx * 10, sy * 6, -1]) cylinder(d = 3.4, h = 9);
    translate([0, 0, 10]) rotate([-90, 0, 0]) cylinder(d = 3.6, h = 22);
}
