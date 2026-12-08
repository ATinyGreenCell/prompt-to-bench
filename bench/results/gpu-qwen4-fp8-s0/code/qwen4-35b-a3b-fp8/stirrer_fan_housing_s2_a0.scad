// Housing for DIY magnetic stirrer (80 mm PC fan)
// Print orientation: upside-down, top plate on bed

// --- Dimensions ---
outer_x = 90;          // Outer width (X) in mm
outer_y = 90;          // Outer depth (Y) in mm
top_thick = 2;         // Top plate thickness in mm
wall_thick = 2.5;      // Wall thickness in mm
total_h = 40;          // Total height in mm (top plate + walls)

hole_dia = 4.5;        // Fan mounting hole diameter (M4 clearance)
hole_spacing = 71.5;   // Fan mounting hole square pattern spacing

notch_w = 12;          // Cable notch width in mm
notch_h = 8;           // Cable notch depth from open edge in mm

$fn = 64;              // Facet count for curved shapes

// --- Derived values ---
inner_x = outer_x - 2 * wall_thick;   // Inner cavity width
inner_y = outer_y - 2 * wall_thick;   // Inner cavity depth
wall_h = total_h - top_thick;         // Wall height above top plate (38 mm)
notch_z = total_h - notch_h;          // Bottom of notch (z = 32)

// --- Model ---
difference() {
    // Outer solid block (top plate + walls as one piece)
    cube([outer_x, outer_y, total_h], center = false);

    // Inner cavity: hollows out the box, leaving top plate and four walls
    translate([wall_thick, wall_thick, top_thick])
        cube([inner_x, inner_y, wall_h + 1]);

    // Four fan mounting holes through the top plate
    for (sx = [-1, 1], sy = [-1, 1]) {
        translate([
            outer_x / 2 + sx * hole_spacing / 2,
            outer_y / 2 + sy * hole_spacing / 2,
            -1
        ])
            cylinder(h = top_thick + 2, d = hole_dia);
    }

    // Cable notch in the front wall (y = 0 side), centred on X
    translate([
        outer_x / 2 - notch_w / 2,
        -1,
        notch_z
    ])
        cube([
            notch_w,
            wall_thick + 2,
            notch_h + 1
        ]);
}