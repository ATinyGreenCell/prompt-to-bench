// L-shaped NEMA 17 mounting bracket

// --- Base plate dimensions ---
base_x_min = -25;       // base plate left edge
base_x_max = 25;        // base plate right edge
base_y_min = 0;         // base plate front edge
base_y_max = 45;        // base plate back edge
base_z_min = 0;         // base plate bottom (bed)
base_z_max = 5;         // base plate top

// --- Vertical motor plate dimensions ---
motor_x_min = -25;      // motor plate left edge
motor_x_max = 25;       // motor plate right edge
motor_y_min = 0;        // motor plate front face
motor_y_max = 5;        // motor plate back face
motor_z_min = 0;        // motor plate bottom
motor_z_max = 50;       // motor plate top

// --- M4 mounting holes in base plate ---
m4_dia = 4.5;           // M4 clearance hole diameter
m4_hole1_x = -17;       // left hole X position
m4_hole2_x = 17;        // right hole X position
m4_hole_y = 30;         // both holes at this Y position

// --- Motor centring boss hole ---
boss_dia = 23;          // centring boss hole diameter
boss_cx = 0;            // boss hole centre X
boss_cz = 28;           // boss hole centre Z

// --- M3 motor screw holes ---
m3_dia = 3.4;           // M3 clearance hole diameter
m3_spacing = 31;        // square pattern spacing (31 mm)
m3_half = m3_spacing / 2;  // half-spacing = 15.5 mm

// --- Gusset dimensions ---
gusset_thick = 5;       // gusset thickness (X direction)
gusset_leg_y = 20;      // leg length along +Y
gusset_leg_z = 20;      // leg length along +Z
gusset_corner_y = 5;    // right-angle corner Y (back of motor plate)
gusset_corner_z = 5;    // right-angle corner Z (top of base plate)

$fn = 64;

module bracket() {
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
            translate([base_x_min, 0, 0])
                rotate([90, 0, 90])
                    linear_extrude(height = gusset_thick)
                        polygon(points = [
                            [gusset_corner_y, gusset_corner_z],
                            [gusset_corner_y + gusset_leg_y, gusset_corner_z],
                            [gusset_corner_y, gusset_corner_z + gusset_leg_z]
                        ]);

            // Right gusset (x = 20 to 25)
            translate([base_x_max - gusset_thick, 0, 0])
                rotate([90, 0, 90])
                    linear_extrude(height = gusset_thick)
                        polygon(points = [
                            [gusset_corner_y, gusset_corner_z],
                            [gusset_corner_y + gusset_leg_y, gusset_corner_z],
                            [gusset_corner_y, gusset_corner_z + gusset_leg_z]
                        ]);
        }

        // --- M4 through-holes in base plate (vertical, along Z) ---
        for (hx = [m4_hole1_x, m4_hole2_x])
            translate([hx, m4_hole_y, -1])
                cylinder(h = base_z_max + 2, d = m4_dia);

        // --- Motor centring boss hole (along Y through motor plate) ---
        translate([boss_cx, motor_y_min - 1, boss_cz])
            rotate([-90, 0, 0])
                cylinder(h = (motor_y_max - motor_y_min) + 2, d = boss_dia);

        // --- Four M3 motor screw holes (along Y through motor plate) ---
        for (dx = [-m3_half, m3_half])
            for (dz = [-m3_half, m3_half])
                translate([boss_cx + dx, motor_y_min - 1, boss_cz + dz])
                    rotate([-90, 0, 0])
                        cylinder(h = (motor_y_max - motor_y_min) + 2, d = m3_dia);
    }
}

bracket();