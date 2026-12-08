$fn = 64;

// Handle dimensions
handle_dia = 8;          // Handle diameter (mm)
handle_h   = 45;         // Handle height (mm)

// Taper (cone) dimensions
taper_bot_dia = 8;       // Diameter at bottom of taper (mm)
taper_top_dia = 3;       // Diameter at top of taper (mm)
taper_h       = 17;      // Taper height (mm)

// Tip dimensions
tip_dia = 3;             // Sphere diameter (mm)
tip_r   = tip_dia / 2;   // Sphere radius (mm)

// Groove dimensions
groove_width = 2;        // Groove width in Z (mm)
groove_depth = 1;        // Groove depth radially (mm)
groove_positions = [10, 15, 20, 25];  // Z centres of grooves (mm)

// Derived values
handle_r = handle_dia / 2;
taper_bot_r = taper_bot_dia / 2;
taper_top_r = taper_top_dia / 2;
groove_outer_r = handle_r + 1;              // Outer radius of cutting ring (overshoot)
groove_inner_r = handle_r - groove_depth;   // Inner radius of cutting ring

// --- Build the pestle with grooves cut ---
difference() {
    union() {
        // (1) Cylindrical handle: z = 0 to z = 45
        cylinder(h = handle_h, r = handle_r);

        // (2) Taper cone: z = 45 to z = 62
        translate([0, 0, handle_h])
            cylinder(h = taper_h, r1 = taper_bot_r, r2 = taper_top_r);

        // (3) Rounded tip: sphere centred at z = 62
        translate([0, 0, handle_h + taper_h])
            sphere(r = tip_r);
    }

    // Cut grip grooves
    for (gz = groove_positions) {
        translate([0, 0, gz - groove_width / 2])
            difference() {
                // Outer cylinder (overshoots handle surface)
                cylinder(h = groove_width, r = groove_outer_r);
                // Inner cylinder defines groove depth
                translate([0, 0, -0.01])
                    cylinder(h = groove_width + 0.02, r = groove_inner_r);
            }
    }
}