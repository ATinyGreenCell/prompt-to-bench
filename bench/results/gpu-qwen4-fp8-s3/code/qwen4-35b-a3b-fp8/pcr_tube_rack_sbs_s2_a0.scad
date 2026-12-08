// 96-well PCR tube rack – ANSI/SLAS footprint
// All dimensions in mm

// --- Block dimensions ---
block_x = 127.76;   // block length (X)
block_y = 85.48;    // block width  (Y)
block_z = 20;       // block height (Z)

// --- Hole parameters ---
hole_dia     = 6.2; // hole diameter
hole_spacing = 9.0; // centre-to-centre spacing
cols         = 12;  // number of columns (along X)
rows         = 8;   // number of rows    (along Y)

// --- A1 hole position from left (−X) and back (−Y) edges ---
a1_from_left = 14.38;
a1_from_back = 11.24;

// --- Chamfer at A1 corner ---
chamfer_leg = 5;    // 45° chamfer leg length

$fn = 64;           // facet count for curved features

// --- Derived: grid extents and centring offsets ---
grid_x = (cols - 1) * hole_spacing;          // 99.0 mm
grid_y = (rows - 1) * hole_spacing;          // 63.0 mm
margin_x = (block_x - grid_x) / 2;           // 14.38 mm
margin_y = (block_y - grid_y) / 2;           // 11.24 mm

// --- Build ---
difference() {

    // Main block, centred on origin, bottom at z = 0
    translate([-block_x / 2, -block_y / 2, 0])
        cube([block_x, block_y, block_z]);

    // 96 vertical through-holes
    for (col = [0 : cols - 1])
        for (row = [0 : rows - 1])
            translate([
                -block_x / 2 + margin_x + col * hole_spacing,
                -block_y / 2 + margin_y + row * hole_spacing,
                -0.5
            ])
                cylinder(h = block_z + 1, d = hole_dia);

    // 45° chamfer on the A1 corner (−X, −Y vertical edge)
    translate([-block_x / 2, -block_y / 2, -0.5])
        linear_extrude(height = block_z + 1)
            polygon([
                [0, 0],
                [chamfer_leg, 0],
                [0, chamfer_leg]
            ]);
}