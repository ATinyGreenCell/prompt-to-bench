// 96-well PCR tube rack – ANSI/SLAS footprint
// All dimensions in mm, measured with calipers

// ---- Block dimensions ----
block_x = 127.76;   // overall length (X)
block_y = 85.48;    // overall width  (Y)
block_z = 20.0;     // overall height (Z)

// ---- Hole parameters ----
hole_dia    = 6.2;  // through-hole diameter
hole_r      = hole_dia / 2;
pitch       = 9.0;  // centre-to-centre spacing
cols        = 12;   // columns along X (A–L)
rows        = 8;    // rows along Y   (1–8)

// ---- A1 position (from left edge and back edge) ----
a1_from_left = 14.38;  // X offset of first hole centre
a1_from_back = 11.24;  // Y offset of first hole centre

// ---- Chamfer (orientation mark at A1 corner) ----
chamfer_leg = 5.0;  // 45° chamfer leg length

$fn = 64;

// ---- Derived: grid centre vs block centre (verification) ----
grid_cx = a1_from_left + (cols - 1) * pitch / 2;   // = 63.88
grid_cy = a1_from_back + (rows - 1) * pitch / 2;    // = 42.74
// block centre = (63.88, 42.74) → grid is centred ✓

// ---- Build ----
difference() {

    // Main block, centred on origin in X and Y, sitting on z = 0
    translate([-block_x / 2, -block_y / 2, 0])
        cube([block_x, block_y, block_z]);

    // 96 vertical through-holes (extend 1 mm past top and bottom)
    for (col = [0 : cols - 1])
        for (row = [0 : rows - 1])
            translate([
                -block_x / 2 + a1_from_left + col * pitch,
                -block_y / 2 + a1_from_back + row * pitch,
                -1
            ])
                cylinder(h = block_z + 2, r = hole_r);

    // 45° chamfer at the A1 corner (left-back = −X, −Y)
    // Cut a triangular prism so the chamfer leg = 5 mm on each edge
    translate([-block_x / 2, -block_y / 2, -1])
        linear_extrude(height = block_z + 2)
            polygon([
                [0,           0          ],
                [chamfer_leg, 0          ],
                [0,           chamfer_leg]
            ]);
}