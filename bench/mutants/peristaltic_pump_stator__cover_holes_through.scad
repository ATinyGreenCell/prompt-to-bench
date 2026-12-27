// KNOWN-WRONG PART (must fail): four corner M3 cover holes drilled all the way through instead of blind 14 mm deep
// SPDX-License-Identifier: CERN-OHL-P-2.0

width = 68;
rear_y = 34;
front_y = 38;
height = 26;
floor_t = 6;
raceway_d = 52;
channel_w = 6.6;
channel_z = 10;
boss_d = 23;
motor_screw_d = 3.4;
motor_pitch = 31;
cover_screw_d = 3.4;
cover_pos = [[-30, -28], [30, -28], [-30, 32], [30, 32]];
raceway_r = raceway_d / 2;

difference() {
    translate([-width / 2, -rear_y, 0]) cube([width, rear_y + front_y, height]);
    translate([0, 0, floor_t]) cylinder(d = raceway_d, h = height - floor_t + 1, $fn = 128);
    for (sx = [-1, 1]) {
        x0 = (sx > 0) ? (raceway_r - channel_w) : (-raceway_r);
        translate([x0, 0, channel_z]) cube([channel_w, front_y + 2, height - channel_z + 1]);
    }
    translate([0, 0, -1]) cylinder(d = boss_d, h = floor_t + 2, $fn = 96);
    for (sx = [-1, 1], sy = [-1, 1])
        translate([sx * motor_pitch / 2, sy * motor_pitch / 2, -1])
            cylinder(d = motor_screw_d, h = floor_t + 2, $fn = 48);
    // DEFECT: through-holes from z = 0 instead of blind from z = 12
    for (p = cover_pos)
        translate([p.x, p.y, -1])
            cylinder(d = cover_screw_d, h = height + 2, $fn = 48);
}
