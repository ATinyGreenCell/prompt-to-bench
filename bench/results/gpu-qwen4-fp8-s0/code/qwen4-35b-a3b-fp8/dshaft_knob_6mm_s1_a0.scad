// Hotplate stirrer replacement knob for 6 mm D-shaft

// --- Named dimensions ---
knob_dia = 30;          // Knob outer diameter (mm)
knob_h   = 15;          // Knob total height (mm)
bore_dia = 6.2;         // D-bore circle diameter (mm)
bore_depth = 12;        // D-bore depth from bottom face (mm)
flat_to_opposite = 4.7; // Distance from flat to opposite arc of D (mm)
n_grooves = 18;         // Number of grip grooves
groove_dia = 2;         // Grip groove diameter (mm)
pointer_w = 1.5;        // Pointer groove width (mm)
pointer_depth = 1;      // Pointer groove depth (mm)
eps = 0.01;             // Small overlap to avoid coplanar faces

$fn = 64;

// --- Derived values ---
bore_r = bore_dia / 2;  // Bore circle radius
flat_offset = bore_dia - flat_to_opposite; // Distance from centre to flat (1.5 mm)

// --- Build knob ---
difference() {
    // Main cylindrical body
    cylinder(h = knob_h, d = knob_dia);

    // D-shaped blind bore from bottom face
    difference() {
        // Cylinder for the bore
        translate([0, 0, -eps])
            cylinder(h = bore_depth + eps, d = bore_dia);
        // Cut the flat side of the D (remove material beyond the flat)
        translate([-(bore_r + 1), flat_offset, -eps - 1])
            cube([2 * (bore_r + 1), bore_r + 1, bore_depth + eps + 2]);
    }

    // Grip grooves: 18 evenly spaced half-cylinders on outer surface
    for (i = [0 : n_grooves - 1]) {
        rotate([0, 0, i * 360 / n_grooves])
            translate([knob_dia / 2, 0, -eps])
                cylinder(h = knob_h + 2 * eps, d = groove_dia);
    }

    // Pointer groove on top face, running from centre to outer edge
    // on the same side as the D-shaft flat (+Y direction)
    translate([0, 0, knob_h - pointer_depth])
        linear_extrude(height = pointer_depth + eps)
            polygon([
                [-pointer_w / 2, 0],
                [ pointer_w / 2, 0],
                [ pointer_w / 2, knob_dia / 2 + 1],
                [-pointer_w / 2, knob_dia / 2 + 1]
            ]);
}