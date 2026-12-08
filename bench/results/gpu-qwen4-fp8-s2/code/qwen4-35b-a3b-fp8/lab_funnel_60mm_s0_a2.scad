// Lab Funnel – upright, wide opening at top

// --- Dimensions (mm) ---
spout_od       = 10;    // Spout outer diameter
spout_h        = 20;    // Spout height (z = 0 to z = 20)
cone_od        = 60;    // Cone outer diameter at rim
cone_h         = 30;    // Cone height (z = 20 to z = 50)
wall           = 1.6;   // Wall thickness everywhere
bore_d         = spout_od - 2 * wall;  // Spout bore = 6.8 mm

$fn = 64;

// --- Derived values ---
spout_or       = spout_od / 2;          // Spout outer radius  = 5.0
cone_or        = cone_od / 2;           // Cone outer radius   = 30.0
bore_r         = bore_d / 2;            // Bore radius         = 3.4
total_h        = spout_h + cone_h;      // Total height        = 50.0

// Cone inner radii (radial offset = wall thickness)
cone_ir_top    = cone_or - wall;        // Inner radius at rim = 28.4
cone_ir_bot    = spout_or - wall;       // Inner radius at junction = 3.4

// Inner cone slope: (cone_ir_top - cone_ir_bot) / cone_h
inner_slope    = (cone_ir_top - cone_ir_bot) / cone_h;

// Extend inner cone 1 mm past top, adjusting r2 to maintain slope
inner_ext_h    = cone_h + 1;
inner_ext_r2   = cone_ir_bot + inner_slope * inner_ext_h;

module funnel() {
    difference() {
        // ---- Outer solid ----
        union() {
            // Spout cylinder
            cylinder(h = spout_h, r = spout_or);
            // Cone
            translate([0, 0, spout_h])
                cylinder(h = cone_h, r1 = spout_or, r2 = cone_or);
        }

        // ---- Inner cavity (through-bore) ----
        union() {
            // Straight bore through spout (extends 1 mm past bottom)
            translate([0, 0, -1])
                cylinder(h = spout_h + 2, r = bore_r);

            // Conical bore through cone section (extends 1 mm past top)
            translate([0, 0, spout_h])
                cylinder(h = inner_ext_h,
                         r1 = cone_ir_bot,
                         r2 = inner_ext_r2);
        }
    }
}

funnel();