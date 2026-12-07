// Housing for DIY magnetic stirrer (80 mm fan)
// Print orientation: upside-down, top plate on bed

// --- Dimensions ---
outer_x = 90;          // outer width (X)
outer_y = 90;          // outer depth (Y)
top_thick = 2;         // top plate thickness
wall_thick = 2.5;      // wall thickness
total_height = 40;     // total height (top plate + walls)

screw_hole_dia = 4.5;  // M4 clearance hole diameter
screw_spacing = 71.5;  // fan mounting hole square pattern spacing

notch_width = 12;      // cable notch width
notch_depth = 8;       // cable notch depth from open edge

$fn = 64;              // facet count for curved shapes

// --- Derived values ---
inner_x = outer_x - 2 * wall_thick;   // inner cavity X
inner_y = outer_y - 2 * wall_thick;   // inner cavity Y
wall_height = total_height - top_thick; // wall height above top plate (38 mm)

// --- Build the housing ---
difference() {
    // Outer solid block
    cube([outer_x, outer_y, total_height], center = false);

    // Inner cavity (hollow out the box, leaving top plate and walls)
    translate([wall_thick, wall_thick, top_thick])
        cube([inner_x, inner_y, wall_height + 0.01]);

    // Four fan mounting screw holes through the top plate
    for (sx = [-1, 1], sy = [-1, 1]) {
        translate([
            outer_x / 2 + sx * screw_spacing / 2,
            outer_y / 2 + sy * screw_spacing / 2,
            -0.01
        ])
            cylinder(h = top_thick + 0.02, d = screw_hole_dia);
    }

    // Cable notch in the front wall (y = 0 side), centred on X
    translate([
        outer_x / 2 - notch_width / 2,
        -0.01,
        total_height - notch_depth
    ])
        cube([
            notch_width,
            wall_thick + 0.02,
            notch_depth + 0.01
        ]);
}