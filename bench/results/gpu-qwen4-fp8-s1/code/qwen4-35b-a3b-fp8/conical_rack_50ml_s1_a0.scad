// Rack for six 50 mL conical (Falcon-type) tubes
// Printed upside down, flipped after printing

// --- Dimensions ---
plate_x = 130;          // Plate length (X)
plate_y = 90;           // Plate width (Y)
plate_t = 4;            // Plate thickness (Z)

hole_dia = 30.5;        // Through-hole diameter
hole_spacing_x = 40;    // Centre-to-centre spacing along X
hole_spacing_y = 40;    // Centre-to-centre spacing along Y

wall_t = 4;             // Wall thickness (Y)
wall_h = 70;            // Wall height from z = 0

$fn = 64;               // Facet count for curved shapes

// --- Derived values ---
// Hole positions: 3 columns (X) x 2 rows (Y), centred on plate
hole_x_positions = [for (i = [-1, 0, 1]) i * hole_spacing_x];
hole_y_positions = [for (j = [-0.5, 0.5]) j * hole_spacing_y];

// --- Build the rack ---
module rack() {
    difference() {
        union() {
            // Flat plate
            translate([-plate_x / 2, -plate_y / 2, 0])
                cube([plate_x, plate_y, plate_t]);

            // Wall along +Y edge (flush with plate edge)
            translate([-plate_x / 2, plate_y / 2 - wall_t, 0])
                cube([plate_x, wall_t, wall_h]);

            // Wall along -Y edge (flush with plate edge)
            translate([-plate_x / 2, -plate_y / 2, 0])
                cube([plate_x, wall_t, wall_h]);
        }

        // Six through-holes in the plate
        for (hx = hole_x_positions) {
            for (hy = hole_y_positions) {
                translate([hx, hy, -0.5])
                    cylinder(d = hole_dia, h = plate_t + 1);
            }
        }
    }
}

rack();