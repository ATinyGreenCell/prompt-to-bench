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

// Cone inner radii (offset inward by wall thickness along the slant)
cone_slope     = (cone_or - spout_or) / cone_h;          // dr/dz of outer surface
cone_ir_top    = cone_or - wall * sqrt(1 + cone_slope^2); // inner radius at rim
cone_ir_bot    = spout_or - wall * sqrt(1 + cone_slope^2); // inner radius at junction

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
            // Straight bore through spout (extends 1 mm past each end)
            translate([0, 0, -1])
                cylinder(h = spout_h + 2, r = bore_r);

            // Conical bore through cone section
            translate([0, 0, spout_h])
                cylinder(h = cone_h + 1,
                         r1 = bore_r,
                         r2 = cone_ir_top);
        }
    }
}

funnel();