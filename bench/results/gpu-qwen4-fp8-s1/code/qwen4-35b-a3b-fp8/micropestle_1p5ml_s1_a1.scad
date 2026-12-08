$fn = 64;

// Handle dimensions
handle_dia = 8;          // Handle diameter (mm)
handle_height = 45;      // Handle height (mm)

// Cone (taper) dimensions
cone_top_dia = 3;        // Diameter at top of cone (mm)
cone_bottom_z = 45;      // Z where cone starts (mm)
cone_top_z = 62;         // Z where cone ends (mm)

// Tip dimensions
tip_dia = 3;             // Sphere diameter (mm)
tip_center_z = 62;       // Z centre of tip sphere (mm)

// Groove dimensions
groove_width = 2;        // Groove width in Z (mm)
groove_depth = 1;        // Groove depth radially (mm)
groove_positions = [10, 15, 20, 25]; // Z centres of grooves (mm)

// --- Build the pestle with grooves cut ---
difference() {
    union() {
        // (1) Cylindrical handle
        cylinder(h = handle_height, d = handle_dia);

        // (2) Tapering cone
        translate([0, 0, cone_bottom_z])
            cylinder(h = cone_top_z - cone_bottom_z, d1 = handle_dia, d2 = cone_top_dia);

        // (3) Rounded tip sphere
        translate([0, 0, tip_center_z])
            sphere(d = tip_dia);
    }

    // Subtract each circumferential groove using a hollow cylinder
    for (gz = groove_positions) {
        translate([0, 0, gz - groove_width / 2 - 0.01])
            difference() {
                cylinder(h = groove_width + 0.02, d = handle_dia + 2);
                translate([0, 0, -0.01])
                    cylinder(h = groove_width + 0.04, d = handle_dia - 2 * groove_depth);
            }
    }
}