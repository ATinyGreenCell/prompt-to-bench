// Housing for DIY magnetic stirrer (80 mm PC fan)
// Print orientation: upside-down, top plate on bed

// --- Dimensions ---
outer_x = 90;          // outer X dimension (mm)
outer_y = 90;          // outer Y dimension (mm)
wall_thickness = 2.5;  // wall thickness (mm)
total_height = 40;     // total height (mm)
top_thickness = 2;     // top plate thickness (mm)

// Fan mounting holes
hole_dia = 4.5;        // M4 clearance hole diameter (mm)
hole_spacing = 71.5;   // square pattern spacing (mm)

// Cable notch
notch_width = 12;      // notch width (mm)
notch_depth = 8;       // notch depth from open edge (mm)

$fn = 64;              // facet count for curved shapes

// --- Derived values ---
inner_x = outer_x - 2 * wall_thickness;   // inner cavity X
inner_y = outer_y - 2 * wall_thickness;   // inner cavity Y
cavity_height = total_height - top_thickness; // cavity height above top plate

// --- Model ---
difference() {
    // Outer solid box
    cube([outer_x, outer_y, total_height], center = false);

    // Inner cavity (open at top, z = top_thickness to total_height)
    translate([wall_thickness, wall_thickness, top_thickness])
        cube([inner_x, inner_y, cavity_height + 0.01]);

    // Four fan mounting holes through the top plate
    for (dx = [-1, 1], dy = [-1, 1]) {
        translate([
            outer_x / 2 + dx * hole_spacing / 2,
            outer_y / 2 + dy * hole_spacing / 2,
            -0.01
        ])
            cylinder(h = top_thickness + 0.02, d = hole_dia);
    }

    // Cable notch in the +Y wall (centred along X, from z = 32 to z = 40)
    translate([
        outer_x / 2 - notch_width / 2,
        outer_y - wall_thickness - 0.01,
        total_height - notch_depth
    ])
        cube([
            notch_width,
            wall_thickness + 0.02,
            notch_depth + 0.01
        ]);
}