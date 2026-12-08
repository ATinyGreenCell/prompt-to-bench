// Lab Funnel – all dimensions in mm

// --- Named dimensions ---
spout_od       = 10;    // Spout outer diameter
spout_h        = 20;    // Spout height (z = 0 to z = 20)
cone_od        = 60;    // Cone outer diameter at rim
cone_h         = 30;    // Cone height (z = 20 to z = 50)
wall           = 1.6;   // Wall thickness everywhere
total_h        = spout_h + cone_h;  // Total height = 50 mm

// Derived
spout_or       = spout_od / 2;          // 5.0
spout_ir       = spout_or - wall;       // 3.4  (bore = 6.8 mm)
cone_or        = cone_od / 2;           // 30.0
cone_ir        = cone_or - wall;        // 28.4
eps            = 0.01;                  // overshoot for clean booleans

$fn = 64;

// --- Build ---
difference() {

    // Outer solid: spout cylinder + cone
    union() {
        cylinder(h = spout_h, r = spout_or);
        translate([0, 0, spout_h])
            cylinder(h = cone_h, r1 = spout_or, r2 = cone_or);
    }

    // Inner bore: spout bore + cone bore (extends past both ends)
    union() {
        translate([0, 0, -eps])
            cylinder(h = spout_h + 2 * eps, r = spout_ir);
        translate([0, 0, spout_h])
            cylinder(h = cone_h + eps, r1 = spout_ir, r2 = cone_ir + eps);
    }
}