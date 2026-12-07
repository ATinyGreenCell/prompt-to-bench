// ── Parameters ──────────────────────────────────────────────────
knob_dia = 30;          // knob outer diameter (mm)
knob_h   = 15;          // knob height (mm)

shaft_dia = 6.2;        // D-bore circle diameter (mm)
shaft_flat_dist = 4.7;  // flat-to-opposite-arc distance (mm)
bore_depth = 12;        // blind bore depth from bottom (mm)

groove_count = 18;      // number of grip grooves
groove_dia   = 2;       // grip groove diameter (mm)

pointer_width = 1.5;    // pointer groove width (mm)
pointer_depth = 1;      // pointer groove depth (mm)

$fn = 64;               // curve resolution

// ── Derived values ──────────────────────────────────────────────
shaft_r = shaft_dia / 2;
flat_offset = shaft_dia - shaft_flat_dist;   // 1.5 mm from centre to flat

// ── Knob body with D-bore and grip grooves ──────────────────────
difference() {

    // Main cylinder
    cylinder(h = knob_h, d = knob_dia);

    // ── D-shaped blind bore (from bottom face upward) ──────────
    //    Flat side faces +X; pointer groove will be on same side.
    translate([0, 0, -0.01])
        difference() {
            cylinder(h = bore_depth + 0.01, d = shaft_dia);
            // Remove the cap beyond the flat (flat at x = +flat_offset)
            translate([flat_offset, -shaft_dia, -0.01])
                cube([shaft_dia, shaft_dia * 2, bore_depth + 0.02]);
        }

    // ── 18 vertical grip grooves on outer surface ──────────────
    for (i = [0 : groove_count - 1]) {
        rotate([0, 0, i * 360 / groove_count])
            translate([knob_dia / 2, 0, -0.01])
                cylinder(h = knob_h + 0.02, d = groove_dia);
    }
}

// ── Pointer groove on top face (same side as D-flat, +X) ────────
//    Main rectangular cut: stops exactly at outer edge in X,
//    does NOT extend above the top face.
translate([0, 0, knob_h - pointer_depth])
    translate([0, -pointer_width / 2, 0])
        cube([knob_dia / 2, pointer_width, pointer_depth]);

//    Small 45° chamfer at the groove entrance (bottom edge) for
//    FDM printability — eliminates the downward-facing overhang.
translate([0, 0, knob_h - pointer_depth])
    rotate([90, 0, 0])
        linear_extrude(height = pointer_width, center = true)
            polygon([[0, 0], [0.5, 0], [0, 0.5]]);