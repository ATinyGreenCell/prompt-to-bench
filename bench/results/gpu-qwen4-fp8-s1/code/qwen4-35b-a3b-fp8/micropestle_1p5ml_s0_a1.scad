$fn = 64;

// Handle dimensions
handle_dia = 8;          // Handle diameter (mm)
handle_height = 45;      // Handle height (mm)

// Cone dimensions
cone_top_dia = 3;        // Cone top diameter (mm)
cone_height = 17;        // Cone height (mm)

// Tip dimensions
tip_dia = 3;             // Sphere tip diameter (mm)

// Groove dimensions
groove_width = 2;        // Groove width in Z (mm)
groove_depth = 1;        // Groove depth radially (mm)
groove_positions = [10, 15, 20, 25];  // Z-centres of grooves

// --- Build the pestle ---

difference() {
    union() {
        // (1) Cylindrical handle: z = 0 to z = 45
        cylinder(h = handle_height, d = handle_dia);

        // (2) Cone: tapers from 8 mm dia at z = 45 to 3 mm dia at z = 62
        translate([0, 0, handle_height])
            cylinder(h = cone_height, d1 = handle_dia, d2 = cone_top_dia);

        // (3) Rounded tip: 3 mm diameter sphere centred at z = 62
        translate([0, 0, handle_height + cone_height])
            sphere(d = tip_dia);
    }

    // --- Cut grip grooves into the handle ---
    // Each groove is a hollow ring (annular cylinder) that removes
    // a 1 mm deep, 2 mm tall band from the handle surface.
    for (z = groove_positions) {
        translate([0, 0, z - groove_width / 2])
            difference() {
                // Outer cylinder: slightly larger than handle to ensure clean cut
                cylinder(h = groove_width, d = handle_dia + 2);
                // Inner cylinder: defines the bottom of the groove
                translate([0, 0, -0.01])
                    cylinder(h = groove_width + 0.02,
                             d = handle_dia - 2 * groove_depth);
            }
    }
}