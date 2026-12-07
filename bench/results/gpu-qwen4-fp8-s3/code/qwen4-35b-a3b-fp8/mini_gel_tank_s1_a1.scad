// Buffer tank for mini horizontal gel-electrophoresis box

// --- Dimensions ---
tank_x = 120;          // Outer length (X)
tank_y = 70;           // Outer width (Y)
tank_z = 40;           // Outer height (Z)
wall   = 3;            // Wall thickness
floor  = 3;            // Floor thickness

plat_x = 60;           // Platform length in X (centred)
plat_top_z = 13;       // Platform top surface z-coordinate

elec_d = 2;            // Electrode wire hole diameter
elec_z = 30;           // Electrode hole centre height (z)

$fn = 64;

// --- Derived values ---
inner_x = tank_x - 2 * wall;   // Inner length  (114 mm)
inner_y = tank_y - 2 * wall;   // Inner width   ( 64 mm)
inner_h = tank_z - floor;      // Inner height  ( 37 mm)

// --- Model ---
difference() {

    // Outer shell (solid block) – bottom at z=0
    translate([-tank_x / 2, -tank_y / 2, 0])
        cube([tank_x, tank_y, tank_z]);

    // Inner cavity – open top, extends 1 mm above top face
    translate([-inner_x / 2, -inner_y / 2, floor])
        cube([inner_x, inner_y, inner_h + 1]);

    // Electrode wire holes through both X-end walls
    for (sx = [-1, 1])
        translate([sx * (tank_x / 2 - wall / 2), 0, elec_z])
            rotate([0, 90, 0])
                cylinder(d = elec_d, h = wall + 2, center = true);
}

// Raised gel-tray platform (solid, spans full inner width)
translate([-plat_x / 2, -inner_y / 2, floor])
    cube([plat_x, inner_y, plat_top_z - floor]);