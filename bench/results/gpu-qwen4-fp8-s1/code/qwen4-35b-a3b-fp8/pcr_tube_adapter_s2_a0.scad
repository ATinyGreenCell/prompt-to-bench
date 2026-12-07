// Adapter sleeve: 0.2 mL PCR tube into 1.5 mL rack hole
// Printed upside-down: collar on bed, sleeve body upward

// --- Dimensions (all mm) ---

collar_dia   = 13;     // collar outer diameter
collar_h     = 1.5;    // collar height (thickness)
body_dia     = 10.8;   // sleeve body outer diameter
body_h       = 20;     // sleeve body height above collar
total_h      = collar_h + body_h;  // total height = 21.5
bore_dia     = 6.2;    // through-bore diameter

$fn = 64;              // facet count for smooth curves

// --- Build the solid ---

module adapter_sleeve() {
    difference() {
        union() {
            // Collar (bottom, sits on the bed)
            cylinder(d = collar_dia, h = collar_h);

            // Sleeve body (rises from collar top)
            translate([0, 0, collar_h])
                cylinder(d = body_dia, h = body_h);
        }

        // Through-bore, open at both ends
        // Extends 1 mm past each face to avoid coplanar cuts
        translate([0, 0, -1])
            cylinder(d = bore_dia, h = total_h + 2);
    }
}

adapter_sleeve();