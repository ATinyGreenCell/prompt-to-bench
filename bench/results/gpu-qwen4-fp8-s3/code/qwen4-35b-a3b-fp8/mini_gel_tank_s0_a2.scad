// Buffer tank for mini horizontal gel-electrophoresis box

// --- Dimensions ---
tank_x = 120;          // Outer length (X)
tank_y = 70;           // Outer width  (Y)
tank_z = 40;           // Outer height (Z)
wall   = 3;            // Wall thickness
floor  = 3;            // Floor thickness

plat_x = 60;           // Platform length in X (centred)
plat_top_z = 13;       // Platform top surface z-coordinate

elec_dia = 2;          // Electrode wire hole diameter
elec_z   = 30;         // Electrode hole centre height (z)

$fn = 64;

// --- Derived values ---
inner_x = tank_x - 2 * wall;   // Inner length  = 114
inner_y = tank_y - 2 * wall;   // Inner width   =  64
inner_z = tank_z - floor;      // Inner height  =  37

// --- Model ---
difference() {
    // Outer shell (solid block)
    translate([-tank_x / 2, -tank_y / 2, 0])
        cube([tank_x, tank_y, tank_z]);

    // Left buffer chamber cavity (negative X side)
    translate([-inner_x / 2, -inner_y / 2, floor])
        cube([(inner_x - plat_x) / 2, inner_y, inner_z + 1]);

    // Right buffer chamber cavity (positive X side)
    translate([plat_x / 2, -inner_y / 2, floor])
        cube([(inner_x - plat_x) / 2, inner_y, inner_z + 1]);

    // Open-top cavity above platform (full inner width, from platform top to above rim)
    translate([-plat_x / 2, -inner_y / 2, plat_top_z])
        cube([plat_x, inner_y, tank_z - plat_top_z + 1]);

    // Electrode wire holes through both X-end walls
    for (side = [-1, 1]) {
        translate([side * (tank_x / 2 + 1), 0, elec_z])
            rotate([0, side * 90, 0])
                cylinder(h = wall + 2, d = elec_dia);
    }
}