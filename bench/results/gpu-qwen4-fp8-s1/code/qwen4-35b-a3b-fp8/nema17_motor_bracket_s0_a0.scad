// L-shaped mounting bracket for NEMA 17 stepper motor

$fn = 64;

// --- Base plate dimensions ---
base_x_min = -25;       // base plate x min
base_x_max = 25;        // base plate x max
base_y_min = 0;         // base plate y min
base_y_max = 45;        // base plate y max
base_z_min = 0;         // base plate z min (bed)
base_z_max = 5;         // base plate z max (thickness)

// --- Base plate M4 through-holes ---
m4_dia = 4.5;           // M4 clearance hole diameter
m4_hole1_x = -17;       // hole 1 x position
m4_hole1_y = 30;        // hole 1 y position
m4_hole2_x = 17;        // hole 2 x position
m4_hole2_y = 30;        // hole 2 y position

// --- Vertical motor plate dimensions ---
motor_x_min = -25;      // motor plate x min
motor_x_max = 25;       // motor plate x max
motor_y_min = 0;        // motor plate y min
motor_y_max = 5;        // motor plate y max (thickness)
motor_z_min = 0;        // motor plate z min
motor_z_max = 50;       // motor plate z max (height)

// --- Motor centring boss hole ---
boss_dia = 23;          // centring boss hole diameter
boss_cx = 0;            // boss hole centre x
boss_cz = 28;           // boss hole centre z

// --- Motor M3 screw holes (31 mm square pattern) ---
m3_dia = 3.4;           // M3 clearance hole diameter
m3_spacing = 31;        // square pattern spacing
m3_cx = 0;              // pattern centre x
m3_cz = 28;             // pattern centre z

// --- Gusset dimensions ---
gusset_thick = 5;       // gusset thickness (along X)
gusset_leg_y = 20;      // gusset leg along Y
gusset_leg_z = 20;      // gusset leg along Z
gusset_corner_y = 5;    // right-angle corner y (junction of plates)
gusset_corner_z = 5;    // right-angle corner z (junction of plates)

// --- Cut overshoot ---
eps = 1;                // overshoot for clean boolean cuts

// ======================== BUILD ========================

difference() {
    union() {
        // Base plate
        translate([base_x_min, base_y_min, base_z_min])
            cube([base_x_max - base_x_min,
                  base_y_max - base_y_min,
                  base_z_max - base_z_min]);

        // Vertical motor plate
        translate([motor_x_min, motor_y_min, motor_z_min])
            cube([motor_x_max - motor_x_min,
                  motor_y_max - motor_y_min,
                  motor_z_max - motor_z_min]);

        // Left gusset (x = -25 to -20)
        translate([motor_x_min, 0, 0])
            rotate([90, 0, 90])
                linear_extrude(height = gusset_thick)
                    polygon([
                        [gusset_corner_y, gusset_corner_z],
                        [gusset_corner_y + gusset_leg_y, gusset_corner_z],
                        [gusset_corner_y, gusset_corner_z + gusset_leg_z]
                    ]);

        // Right gusset (x = 20 to 25)
        translate([motor_x_max - gusset_thick, 0, 0])
            rotate([90, 0, 90])
                linear_extrude(height = gusset_thick)
                    polygon([
                        [gusset_corner_y, gusset_corner_z],
                        [gusset_corner_y + gusset_leg_y, gusset_corner_z],
                        [gusset_corner_y, gusset_corner_z + gusset_leg_z]
                    ]);
    }

    // --- Cut M4 holes through base plate ---
    for (pos = [[m4_hole1_x, m4_hole1_y], [m4_hole2_x, m4_hole2_y]]) {
        translate([pos[0], pos[1], base_z_min - eps])
            cylinder(h = base_z_max - base_z_min + 2 * eps, d = m4_dia);
    }

    // --- Cut centring boss hole through motor plate (along Y) ---
    translate([boss_cx, motor_y_min - eps, boss_cz])
        rotate([-90, 0, 0])
            cylinder(h = motor_y_max - motor_y_min + 2 * eps, d = boss_dia);

    // --- Cut four M3 screw holes through motor plate (along Y) ---
    half = m3_spacing / 2;
    for (dx = [-half, half], dz = [-half, half]) {
        translate([m3_cx + dx, motor_y_min - eps, m3_cz + dz])
            rotate([-90, 0, 0])
                cylinder(h = motor_y_max - motor_y_min + 2 * eps, d = m3_dia);
    }
}