// Bench rack for 1.5 mL microcentrifuge tubes

// Block dimensions
block_length = 106;   // X dimension (mm)
block_width  = 72;    // Y dimension (mm)
block_height = 30;    // Z dimension (mm)

// Hole grid parameters
hole_diameter = 11.2; // diameter of each tube hole (mm)
hole_depth    = 25;   // depth of each hole from top (mm)
pitch_x       = 16;   // centre-to-centre spacing along X (mm)
pitch_y       = 16;   // centre-to-centre spacing along Y (mm)
cols          = 6;    // number of columns (along X)
rows          = 4;    // number of rows (along Y)

$fn = 64;

// Derived values
floor_thickness = block_height - hole_depth; // 5 mm solid floor

difference() {
    // Main block centred on origin in X and Y, resting on XY plane
    translate([0, 0, block_height / 2])
        cube([block_length, block_width, block_height], center = true);

    // 24 vertical holes in a 4×6 grid, centred on the block
    for (i = [0 : cols - 1]) {
        for (j = [0 : rows - 1]) {
            x_pos = (i - (cols - 1) / 2) * pitch_x;
            y_pos = (j - (rows - 1) / 2) * pitch_y;
            // Hole extends from floor level up past the top face
            translate([x_pos, y_pos, floor_thickness])
                cylinder(h = hole_depth + 1, d = hole_diameter);
        }
    }
}