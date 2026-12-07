// === Tube Rack for 50 mL Conical Tubes ===
// Printed upside down; flipped after printing so tubes insert from above.

// --- Dimensions ---
plate_x       = 130;   // Plate length (X)
plate_y       = 90;    // Plate width (Y)
plate_z       = 4;     // Plate thickness (Z)

hole_dia      = 30.5;  // Through-hole diameter for 50 mL tubes
hole_rows     = 2;     // Number of rows along Y
hole_cols     = 3;     // Number of columns along X
hole_pitch_x  = 40;    // Centre-to-centre spacing along X
hole_pitch_y  = 40;    // Centre-to-centre spacing along Y

wall_z        = 70;    // Wall height from bed (Z)
wall_thick    = 4;     // Wall thickness (Y)

$fn = 64;              // Facet count for curved surfaces

// --- Derived ---
eps = 0.01;            // Small overlap to avoid coplanar faces

// --- Hole centre positions (centred on plate) ---
x_start = -(hole_cols - 1) * hole_pitch_x / 2;
y_start = -(hole_rows - 1) * hole_pitch_y / 2;

// --- Build ---
module tube_rack() {
    difference() {
        union() {
            // Flat base plate
            translate([-plate_x / 2, -plate_y / 2, 0])
                cube([plate_x, plate_y, plate_z]);

            // Wall along +Y long edge (flush with plate edge)
            translate([-plate_x / 2, plate_y / 2 - wall_thick, 0])
                cube([plate_x, wall_thick, wall_z]);

            // Wall along -Y long edge (flush with plate edge)
            translate([-plate_x / 2, -plate_y / 2, 0])
                cube([plate_x, wall_thick, wall_z]);
        }

        // Six through-holes in the plate
        for (col = [0 : hole_cols - 1])
            for (row = [0 : hole_rows - 1])
                translate([
                    x_start + col * hole_pitch_x,
                    y_start + row * hole_pitch_y,
                    -eps
                ])
                    cylinder(h = plate_z + 2 * eps, d = hole_dia);
    }
}

tube_rack();