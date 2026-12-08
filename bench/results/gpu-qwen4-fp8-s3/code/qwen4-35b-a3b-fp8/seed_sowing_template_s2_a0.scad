// Sowing template for 90 mm Petri dish

// --- Named dimensions ---
disc_dia = 85;          // Disc diameter (mm)
disc_thick = 2;         // Disc thickness (mm)
hole_dia = 3;           // Through-hole diameter (mm)
hole_spacing = 9;       // Centre-to-centre hole spacing (mm)
grid_n = 7;             // Number of holes per row/column
notch_width = 10;       // Orientation notch width in X (mm)
notch_depth = 4;        // Orientation notch depth in Y from rim (mm)

$fn = 64;               // Facet count for curved shapes

// --- Derived values ---
disc_r = disc_dia / 2;  // Disc radius
grid_span = (grid_n - 1) * hole_spacing; // Total span of hole grid

// --- Build the part ---
difference() {
    // Main disc
    cylinder(h = disc_thick, r = disc_r);

    // 7x7 grid of through-holes, centred on origin
    for (ix = [0 : grid_n - 1]) {
        for (iy = [0 : grid_n - 1]) {
            translate([
                (ix - (grid_n - 1) / 2) * hole_spacing,
                (iy - (grid_n - 1) / 2) * hole_spacing,
                -0.01                          // extend below bottom face
            ])
                cylinder(h = disc_thick + 0.02, d = hole_dia);
        }
    }

    // Rectangular orientation notch on +Y rim, centred on Y axis
    // Extends 1 mm past the outer rim to ensure clean cut
    translate([
        -notch_width / 2,
        disc_r - notch_depth,
        -0.01                                  // extend below bottom face
    ])
        cube([
            notch_width,
            notch_depth + 1,                   // extend past outer rim
            disc_thick + 0.02                  // extend past top face
        ]);
}