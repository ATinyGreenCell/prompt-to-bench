// Sowing template for 90 mm Petri dish

// --- Dimensions ---
disc_dia = 85;          // disc diameter (mm)
disc_thick = 2;         // disc thickness (mm)
hole_dia = 3;           // through-hole diameter (mm)
hole_spacing = 9;       // centre-to-centre hole spacing (mm)
grid_n = 7;             // number of holes per row/column
notch_width = 10;       // orientation notch width in X (mm)
notch_depth = 4;        // orientation notch depth in Y from rim (mm)

$fn = 64;               // facet count for curved shapes

// --- Derived values ---
disc_r = disc_dia / 2;  // disc radius

// --- Build ---
difference() {
    // Main disc
    cylinder(h = disc_thick, r = disc_r);

    // 7x7 grid of through-holes centred on origin
    for (ix = [0 : grid_n - 1])
        for (iy = [0 : grid_n - 1])
            translate([
                (ix - (grid_n - 1) / 2) * hole_spacing,
                (iy - (grid_n - 1) / 2) * hole_spacing,
                -0.5
            ])
                cylinder(h = disc_thick + 1, d = hole_dia);

    // Rectangular orientation notch on +Y rim, centred on Y axis
    translate([
        -notch_width / 2,
        disc_r - notch_depth,
        -0.5
    ])
        cube([notch_width, notch_depth + 1, disc_thick + 1]);
}