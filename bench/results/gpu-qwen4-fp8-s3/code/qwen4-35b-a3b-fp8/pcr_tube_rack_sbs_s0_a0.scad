// 96-well PCR tube rack – ANSI/SLAS footprint
// All dimensions in mm

// ---- Block dimensions ----
block_x = 127.76;   // overall length (X)
block_y = 85.48;    // overall width  (Y)
block_z = 20.0;     // overall height (Z)

// ---- Hole parameters ----
hole_dia    = 6.2;  // through-hole diameter
hole_r      = hole_dia / 2;
hole_pitch  = 9.0;  // centre-to-centre spacing
cols        = 12;   // columns along X (A–H)
rows        = 8;    // rows    along Y (1–12)

// ---- A1 hole position (from left edge, from back edge) ----
a1_x = 14.38;       // distance from left edge to column-1 centre
a1_y = 11.24;       // distance from back edge to row-1 centre

// ---- Chamfer at A1 corner ----
chamfer_leg = 5.0;  // 45° chamfer leg length

$fn = 64;           // facet count for curved surfaces

// ---- Derived origin offset (block centred on X-Y origin) ----
ox = -block_x / 2;  // left edge  X
oy = -block_y / 2;  // back edge  Y

// ---- Main body ----
difference() {

    // Solid block sitting on XY plane
    translate([ox, oy, 0])
        cube([block_x, block_y, block_z]);

    // 96 vertical through-holes (extend 1 mm past each face)
    for (r = [0 : rows - 1])
        for (c = [0 : cols - 1])
            translate([
                ox + a1_x + c * hole_pitch,
                oy + a1_y + r * hole_pitch,
                -1
            ])
                cylinder(h = block_z + 2, r = hole_r);

    // 45° chamfer at A1 corner (left-back vertical edge)
    translate([ox, oy, -1])
        linear_extrude(height = block_z + 2)
            polygon([
                [0,          0         ],
                [chamfer_leg, 0         ],
                [0,          chamfer_leg ]
            ]);
}