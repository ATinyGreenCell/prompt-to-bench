// Bench rack for 1.5 mL microcentrifuge tubes

// Block dimensions
block_length = 106;   // X dimension (mm)
block_width  = 72;    // Y dimension (mm)
block_height = 30;    // Z dimension (mm)

// Hole parameters
hole_diameter = 11.2; // diameter of each tube hole (mm)
hole_depth    = 25;   // depth of each hole (mm)
floor_thickness = 5;  // solid floor at bottom (mm)

// Grid parameters
rows    = 4;          // number of rows along Y
cols    = 6;          // number of columns along X
pitch   = 16;         // centre-to-centre spacing (mm)

$fn = 64;

// Build the rack
difference() {
    // Main block centred on origin in X and Y, resting on XY plane
    translate([0, 0, block_height / 2])
        cube([block_length, block_width, block_height], center = true);

    // 24 vertical holes in a 4×6 grid, centred on the block
    for (i = [0 : rows - 1]) {
        for (j = [0 : cols - 1]) {
            // Compute X and Y position relative to grid centre
            x_pos = (j - (cols - 1) / 2) * pitch;
            y_pos = (i - (rows - 1) / 2) * pitch;

            // Hole starts at floor level and extends 1 mm above top face
            translate([x_pos, y_pos, floor_thickness])
                cylinder(h = hole_depth + 1, d = hole_diameter);
        }
    }
}