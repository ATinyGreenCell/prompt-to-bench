// Adapter sleeve: 0.2 mL PCR tube into 1.5 mL rack hole
// Printed upside-down: collar on bed, sleeve body upward

// --- Dimensions (mm) ---
collar_dia   = 13;      // collar outer diameter
collar_h     = 1.5;     // collar height (thickness)
body_dia     = 10.8;    // sleeve body outer diameter
total_h      = 21.5;    // total height (collar bottom to body top)
bore_dia     = 6.2;     // through-bore diameter

$fn = 64;               // facet count for smooth curves

// --- Derived ---
body_h = total_h - collar_h;   // body height above collar (20 mm)

// --- Build ---
module adapter_sleeve() {
    difference() {
        union() {
            // Collar (bottom, rests on bed)
            cylinder(h = collar_h, d = collar_dia);

            // Sleeve body (rises from collar top)
            translate([0, 0, collar_h])
                cylinder(h = body_h, d = body_dia);
        }

        // Through-bore: extends 1 mm past each end to avoid coplanar faces
        translate([0, 0, -1])
            cylinder(h = total_h + 2, d = bore_dia);
    }
}

adapter_sleeve();