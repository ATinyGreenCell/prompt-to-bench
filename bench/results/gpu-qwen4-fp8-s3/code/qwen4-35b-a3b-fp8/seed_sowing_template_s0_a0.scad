// Sowing template for 90 mm Petri dish

// --- Dimensions ---
disc_dia = 85;          // Disc diameter (mm)
disc_thick = 2;         // Disc thickness (mm)
hole_dia = 3;           // Through-hole diameter (mm)
hole_spacing = 9;       // Centre-to-centre hole spacing (mm)
grid_nx = 7;            // Number of holes in X
grid_ny = 7;            // Number of holes in Y
notch_width = 10;       // Orientation notch width in X (mm)
notch_depth = 4;        // Orientation notch depth in Y from rim (mm)

$fn = 64;               // Facet count for curved shapes

// --- Derived values ---
disc_r = disc_dia / 2;  // Disc radius
notch_y_inner = disc_r - notch_depth; // Y coordinate of notch inner edge

// --- Build ---
difference() {
    // Main disc
    cylinder(h = disc_thick, r = disc_r);

    // 7x7 grid of through-holes centred on origin
    for (ix = [0 : grid_nx - 1])
        for (iy = [0 : grid_ny - 1])
            translate([
                (ix - (grid_nx - 1) / 2) * hole_spacing,
                (iy - (grid_ny - 1) / 2) * hole_spacing,
                -0.01
            ])
                cylinder(h = disc_thick + 0.02, d = hole_dia);

    // Rectangular orientation notch on +Y rim, centred on Y axis
    translate([
        -notch_width / 2,
        notch_y_inner,
        -0.01
    ])
        cube([
            notch_width,
            notch_depth + 1,   // extend 1 mm past rim to ensure clean cut
            disc_thick + 0.02
        ]);
}