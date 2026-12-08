// === Hotplate Stirrer Replacement Knob ===

// --- Named Dimensions ---
knob_dia = 30;          // Knob outer diameter (mm)
knob_h = 15;            // Knob total height (mm)
bore_dia = 6.2;         // D-bore circle diameter (mm)
bore_depth = 12;        // D-bore depth from bottom (mm)
flat_to_opposite = 4.7; // Distance from flat to opposite arc (mm)
num_grooves = 18;       // Number of grip grooves
groove_dia = 2;         // Grip groove cylinder diameter (mm)
pointer_w = 1.5;        // Pointer groove width (mm)
pointer_d = 1;          // Pointer groove depth (mm)
eps = 0.01;             // Small offset to avoid coplanar faces

$fn = 64;

// --- Derived Values ---
knob_r = knob_dia / 2;
bore_r = bore_dia / 2;
flat_offset = bore_r - flat_to_opposite; // Distance from bore centre to flat

// --- Build Knob ---
difference() {
    // Main cylindrical body
    cylinder(h = knob_h, d = knob_dia);

    // D-shaped blind bore from bottom face
    // Flat on the -X side; pointer also on -X side
    intersection() {
        translate([0, 0, -eps])
            cylinder(h = bore_depth + eps, d = bore_dia);
        translate([0, 0, -1])
            cylinder(h = bore_depth + 2, r = bore_r + 1);
        translate([-bore_r - 1, -bore_r - 1, -1])
            cube([flat_offset + bore_r + 1, bore_dia + 2, bore_depth + 2]);
    }

    // 18 evenly spaced vertical grip grooves (half-cylinders on outer surface)
    for (i = [0 : num_grooves - 1]) {
        rotate([0, 0, i * 360 / num_grooves])
            translate([knob_r, 0, -eps])
                cylinder(h = knob_h + 2 * eps, d = groove_dia);
    }

    // Pointer groove on top face, running from centre to outer edge
    // on the same side as the D-bore flat (-X direction)
    translate([-knob_r - 1, -pointer_w / 2, knob_h - pointer_d])
        cube([knob_r + 1, pointer_w, pointer_d + eps]);
}