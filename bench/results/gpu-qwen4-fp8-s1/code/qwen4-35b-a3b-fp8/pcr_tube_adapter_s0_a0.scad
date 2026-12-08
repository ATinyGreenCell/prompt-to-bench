// Adapter sleeve: 0.2 mL PCR tube into 1.5 mL rack hole
// All dimensions in mm

// --- Named dimensions ---
collar_dia  = 13;    // collar outer diameter
collar_h    = 1.5;   // collar height (z = 0 to 1.5)
body_dia    = 10.8;  // sleeve body outer diameter
total_h     = 21.5;  // total height from bed to top
bore_dia    = 6.2;   // through-bore diameter
fn          = 64;    // facet count for curved surfaces

// --- Derived ---
body_h = total_h - collar_h;  // body height above collar (20 mm)

// --- Build the part ---
difference() {
    union() {
        // Collar (bottom, rests on bed)
        cylinder(h = collar_h, d = collar_dia, $fn = fn);

        // Sleeve body (rises from collar top to total height)
        translate([0, 0, collar_h])
            cylinder(h = body_h, d = body_dia, $fn = fn);
    }

    // Through-bore: extends 1 mm past each end to avoid coplanar faces
    translate([0, 0, -1])
        cylinder(h = total_h + 2, d = bore_dia, $fn = fn);
}