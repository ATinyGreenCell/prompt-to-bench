// Peristaltic pump stator housing for a NEMA 17 stepper motor and 6.4 mm OD tubing
// Category: hardware. Circular 52 mm stator raceway over a 6 mm NEMA 17 motor floor
// (23 mm pilot boss bore + 31 mm M3 bolt square), two parallel 6.6 mm tangential
// tubing exit channels stepping up 4 mm above the raceway floor, and four blind M3
// cover-plate holes on a 60 mm square.
// Print: PETG or PLA, motor-mounting base on the bed (z = 0), 0.2 mm layers,
// 4 perimeters, no supports required.
// SPDX-License-Identifier: CERN-OHL-P-2.0

/* [Housing] */
// outer block width (X), front/rear extents from raceway axis (Y), and height (Z)
width = 68; // 0.1
rear_y = 34; // 0.1
front_y = 38; // 0.1
height = 26; // 0.1
// motor-mounting floor thickness
floor_t = 6; // 0.1

/* [Raceway and tubing channels] */
// circular stator raceway inner diameter (centred at x = 0, y = 0)
raceway_d = 52; // 0.1
// tangential tubing channel width (for 6.4 mm OD Masterflex L/S 16 silicone tubing)
channel_w = 6.6; // 0.1
// height of the tangential channel floor above the bed
channel_z = 10; // 0.1

/* [NEMA 17 motor mount] */
// centring pilot boss bore diameter (NEMA 17 boss is 22 mm)
boss_d = 23; // 0.1
// M3 clearance hole diameter and square bolt pitch
motor_screw_d = 3.4; // 0.1
motor_pitch = 31; // 0.1

/* [Cover mounting holes] */
// blind M3 cover-plate hole diameter, depth from top face, and XY coordinates
cover_screw_d = 3.4; // 0.1
cover_depth = 14; // 0.1
cover_pos = [[-30, -28], [30, -28], [-30, 32], [30, 32]];

/* [Hidden] */
eps = 0.01;
raceway_r = raceway_d / 2;

difference() {
    translate([-width / 2, -rear_y, 0])
        cube([width, rear_y + front_y, height]);
    // circular stator raceway cavity (z = floor_t to height)
    translate([0, 0, floor_t])
        cylinder(d = raceway_d, h = height - floor_t + 1, $fn = 128);
    // two tangential tubing exit channels along +Y (outer wall tangent at x = +-raceway_r)
    for (sx = [-1, 1]) {
        x0 = (sx > 0) ? (raceway_r - channel_w) : (-raceway_r);
        translate([x0, 0, channel_z])
            cube([channel_w, front_y + 2, height - channel_z + 1]);
    }
    // NEMA 17 pilot boss bore and four M3 motor holes through the floor
    translate([0, 0, -1])
        cylinder(d = boss_d, h = floor_t + 2, $fn = 96);
    for (sx = [-1, 1], sy = [-1, 1])
        translate([sx * motor_pitch / 2, sy * motor_pitch / 2, -1])
            cylinder(d = motor_screw_d, h = floor_t + 2, $fn = 48);
    // four blind M3 cover-plate holes from the top face
    for (p = cover_pos)
        translate([p.x, p.y, height - cover_depth])
            cylinder(d = cover_screw_d, h = cover_depth + 1, $fn = 48);
}
