// Buffer tank for mini horizontal gel-electrophoresis box

// --- Dimensions ---
outer_x = 120;       // Outer length (X)
outer_y = 70;        // Outer width (Y)
outer_z = 40;        // Outer height (Z)
wall = 3;            // Wall thickness
floor_t = 3;         // Floor thickness

// Inner dimensions
inner_x = outer_x - 2 * wall;   // 114 mm
inner_y = outer_y - 2 * wall;   // 64 mm
inner_z = outer_z - floor_t;    // 37 mm (usable height above floor)

// Platform
plat_x = 60;         // Platform length in X (centred)
plat_top_z = 13;     // Top of platform from z = 0 (10 mm above inner floor)

// Electrode wire holes
hole_d = 2;          // Hole diameter
hole_z = 30;         // Hole centre height from z = 0
// hole_y = 0 (centred in Y)

$fn = 64;

// --- Build the tank ---
difference() {
    union() {
        // Outer shell (solid block)
        translate([-outer_x / 2, -outer_y / 2, 0])
            cube([outer_x, outer_y, outer_z]);

        // Raised gel-tray platform (added inside the cavity)
        // Spans full inner width in Y, centred in X, top at z = 13
        translate([-plat_x / 2, -inner_y / 2, floor_t])
            cube([plat_x, inner_y, plat_top_z - floor_t]);
    }

    // --- Subtract inner cavity (open top) ---
    // Extends 1 mm above the top to ensure clean open-top cut
    translate([-inner_x / 2, -inner_y / 2, floor_t])
        cube([inner_x, inner_y, inner_z + 1]);

    // --- Electrode wire holes through both X-end walls ---
    // Hole along X at y = 0, z = 30; extends 1 mm past each outer face
    translate([-outer_x / 2 - 1, 0, hole_z])
        rotate([0, 90, 0])
            cylinder(h = outer_x + 2, d = hole_d);
}