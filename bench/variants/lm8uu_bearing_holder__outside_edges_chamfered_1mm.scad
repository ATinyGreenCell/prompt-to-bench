// KNOWN-RIGHT ALTERNATIVE (must pass): every outside edge has the 1 mm chamfer that the prompt allows, also the
// rims of the pocket, the notches and the tunnel, and the curves are coarser ($fn = 40)
// SPDX-License-Identifier: CERN-OHL-P-2.0
$fn = 40;
size = [31, 24, 20];
c = 1;
module chamfered_block() hull() {
    translate([-size.x / 2 + c, -size.y / 2 + c, 0]) cube([size.x - 2 * c, size.y - 2 * c, size.z]);
    translate([-size.x / 2 + c, -size.y / 2, c]) cube([size.x - 2 * c, size.y, size.z - 2 * c]);
    translate([-size.x / 2, -size.y / 2 + c, c]) cube([size.x, size.y - 2 * c, size.z - 2 * c]);
}
module opening(r) hull() for (z = [15, 30]) translate([0, z]) circle(r);
module along_x(x0, r0, x1, r1) hull() {        // an opening that changes its radius from x0 to x1
    translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.001) opening(r0);
    translate([x1, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.001) opening(r1);
}
module rim(l, w) translate([0, 0, size.z - c]) hull() {
    translate([-l / 2, -w / 2, 0]) cube([l, w, 0.001]);
    translate([-l / 2 - c, -w / 2 - c, c]) cube([l + 2 * c, w + 2 * c, 1]);
}
difference() {
    chamfered_block();
    along_x(-12.3, 7.7, 12.3, 7.7);                                             // pocket
    along_x(-16, 5, 16, 5);                                                     // rod notches
    for (s = [-1, 1]) along_x(s * (size.x / 2 - c), 5, s * (size.x / 2 + 0.01), 5 + c);
    rim(24.6, 15.4);
    rim(40, 10);
    translate([-2.75, -13, 2.3]) cube([5.5, 26, 3]);                            // tie tunnel
    for (s = [-1, 1]) hull() {
        translate([-2.75, s * (size.y / 2 - c) - 0.0005, 2.3]) cube([5.5, 0.001, 3]);
        translate([-2.75 - c, s * (size.y / 2 + 0.01) - 0.0005, 2.3 - c]) cube([5.5 + 2 * c, 0.001, 3 + 2 * c]);
    }
    for (x = [-8, 8]) translate([x, 0, 0]) {
        translate([0, 0, -1]) cylinder(d = 3.4, h = 10);
        translate([0, 0, -0.01]) cylinder(d1 = 3.4 + 2 * c, d2 = 3.4, h = c);   // rim on the bed
        translate([0, 0, 3.5]) cylinder(d = 6.5, h = 10);
    }
}
