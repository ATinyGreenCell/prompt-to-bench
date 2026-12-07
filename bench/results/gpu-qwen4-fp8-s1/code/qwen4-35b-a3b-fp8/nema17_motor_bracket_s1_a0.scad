// L-shaped mounting bracket for NEMA 17 stepper motor

$fn = 64;

// Base plate dimensions
base_x_min = -25;   // left edge
base_x_max =  25;   // right edge
base_y_min =   0;   // front edge
base_y_max =  45;   // back edge
base_z_min =   0;   // bottom (bed)
base_z_max =   5;   // top

// Base plate M4 through-holes
m4_dia = 4.5;       // M4 clearance hole diameter
m4_hole_x1 = -17;   // left hole x
m4_hole_x2 =  17;   // right hole x
m4_hole_y  =  30;   // both holes y

// Vertical motor plate dimensions
motor_x_min = -25;  // left edge
motor_x_max =  25;  // right edge
motor_y_min =   0;  // front face
motor_y_max =   5;  // back face
motor_z_min =   0;  // bottom
motor_z_max =  50;  // top

// Motor centring boss hole (cut along Y axis)
boss_dia = 23;      // centring boss diameter
boss_cx  =   0;     // centre x
boss_cz  =  28;     // centre z

// Motor M3 mounting holes (31 mm square pattern)
m3_dia    = 3.4;    // M3 clearance hole diameter
m3_spacing = 31;    // square pattern spacing
m3_half   = m3_spacing / 2;  // 15.5 mm half-spacing

// Gusset dimensions
gusset_thick =  5;  // thickness (along X)
gusset_leg_y  = 20;  // leg along +Y
gusset_leg_z  = 20;  // leg along +Z
gusset_y0     =  5;  // right-angle corner y (back of motor plate)
gusset_z0     =  5;  // right-angle corner z (top of base plate)

// --- Build the bracket ---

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
                    polygon([[gusset_y0, gusset_z0],
                             [gusset_y0 + gusset_leg_y, gusset_z0],
                             [gusset_y0, gusset_z0 + gusset_leg_z]]);

        // Right gusset (x = 20 to 25)
        translate([motor_x_max - gusset_thick, 0, 0])
            rotate([90, 0, 90])
                linear_extrude(height = gusset_thick)
                    polygon([[gusset_y0, gusset_z0],
                             [gusset_y0 + gusset_leg_y, gusset_z0],
                             [gusset_y0, gusset_z0 + gusset_leg_z]]);
    }

    // M4 through-holes in base plate (cut along Z)
    for (hx = [m4_hole_x1, m4_hole_x2])
        translate([hx, m4_hole_y, -1])
            cylinder(h = base_z_max + 2, d = m4_dia);

    // Motor centring boss hole (cut along Y through motor plate)
    translate([boss_cx, motor_y_min - 1, boss_cz])
        rotate([-90, 0, 0])
            cylinder(h = (motor_y_max - motor_y_min) + 2, d = boss_dia);

    // Four M3 motor mounting holes (cut along Y through motor plate)
    for (dx = [-m3_half, m3_half])
        for (dz = [-m3_half, m3_half])
            translate([boss_cx + dx, motor_y_min - 1, boss_cz + dz])
                rotate([-90, 0, 0])
                    cylinder(h = (motor_y_max - motor_y_min) + 2, d = m3_dia);
}