// Rack for six 50 mL conical (Falcon-type) tubes
// Printed upside down, flipped after printing

// --- Dimensions (all mm) ---

plate_x       = 130;    // Plate length (X)
plate_y       = 90;     // Plate width (Y)
plate_z       = 4;      // Plate thickness

hole_dia      = 30.5;   // Through-hole diameter
hole_spacing  = 40;     // Centre-to-centre spacing (both directions)

wall_z        = 70;     // Wall height from bed (z = 0 to wall_z)
wall_thick    = 4;      // Wall thickness (Y)

$fn           = 64;     // Facets for curved shapes

// --- Derived values ---

hole_positions_x = [-hole_spacing, 0, hole_spacing];           // 3 columns
hole_positions_y = [-hole_spacing / 2, hole_spacing / 2];      // 2 rows

// --- Build ---

difference() {
    union() {
        // Flat plate on the bed
        translate([-plate_x / 2, -plate_y / 2, 0])
            cube([plate_x, plate_y, plate_z]);

        // Wall along +Y long edge (flush with plate edge)
        translate([-plate_x / 2, plate_y / 2 - wall_thick, 0])
            cube([plate_x, wall_thick, wall_z]);

        // Wall along -Y long edge (flush with plate edge)
        translate([-plate_x / 2, -plate_y / 2, 0])
            cube([plate_x, wall_thick, wall_z]);
    }

    // Six through-holes in the plate (2 rows × 3 columns)
    for (x = hole_positions_x) {
        for (y = hole_positions_y) {
            translate([x, y, -0.5])
                cylinder(h = plate_z + 1, d = hole_dia);
        }
    }
}