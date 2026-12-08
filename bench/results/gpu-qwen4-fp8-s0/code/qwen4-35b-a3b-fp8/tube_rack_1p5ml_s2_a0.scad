// Bench rack for 1.5 mL microcentrifuge tubes

// Block dimensions
block_length = 106;   // X dimension (mm)
block_width  = 72;    // Y dimension (mm)
block_height = 30;    // Z dimension (mm)

// Hole parameters
hole_diameter = 11.2; // diameter of each tube hole (mm)
hole_depth    = 25;   // depth of each hole from top (mm)
floor_thickness = 5;  // solid floor at bottom (mm)

// Grid parameters
rows    = 4;          // number of rows along Y
cols    = 6;          // number of columns along X
spacing = 16;         // centre-to-centre spacing (mm)

$fn = 64;

// Compute grid offsets so the grid is centred on the block
x_offset = (cols - 1) * spacing / 2;
y_offset = (rows - 1) * spacing / 2;

module tube_rack() {
    difference() {
        // Solid block centred on origin in X and Y, resting on XY plane
        translate([-block_length / 2, -block_width / 2, 0])
            cube([block_length, block_width, block_height]);

        // 24 vertical holes in a 4×6 grid, open at top, closed at bottom
        for (i = [0 : rows - 1]) {
            for (j = [0 : cols - 1]) {
                translate([
                    j * spacing - x_offset,
                    i * spacing - y_offset,
                    floor_thickness
                ])
                    cylinder(h = hole_depth + 1, d = hole_diameter);
            }
        }
    }
}

tube_rack();