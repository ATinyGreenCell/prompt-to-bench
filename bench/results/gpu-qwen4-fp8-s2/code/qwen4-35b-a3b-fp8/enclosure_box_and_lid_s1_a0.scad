// ============================================================
// Two-part electronics enclosure (box + lid) – print together
// ============================================================

// --- Box dimensions ---
box_x = 70;          // outer length (X)
box_y = 50;          // outer width  (Y)
box_z = 30;          // outer height (Z)
wall  = 2;           // wall thickness
floor = 2;           // floor thickness

// --- Lid dimensions ---
lid_x       = 70;    // lid plate length (X)
lid_y       = 50;    // lid plate width  (Y)
lid_t       = 2;     // lid plate thickness
lip_t       = 1.5;   // lip wall thickness
lip_h       = 4;     // lip height
lip_ox      = 65.6;  // lip outer size X
lip_oy      = 45.6;  // lip outer size Y

// --- Layout ---
gap = 10;            // gap between parts on the bed

// --- Quality ---
$fn = 64;

// ============================================================
// Part 1 – Box (centred on origin, open top)
// ============================================================
module box() {
    difference() {
        // Outer shell
        translate([-box_x / 2, -box_y / 2, 0])
            cube([box_x, box_y, box_z]);

        // Inner cavity – extends 0.01 mm past the open top
        translate([-box_x / 2 + wall,
                   -box_y / 2 + wall,
                   floor])
            cube([box_x - 2 * wall,
                  box_y - 2 * wall,
                  box_z - floor + 0.01]);
    }
}

// ============================================================
// Part 2 – Lid (printed upside-down: plate on bed, lip up)
// ============================================================
module lid() {
    // Plate
    translate([-lid_x / 2, -lid_y / 2, 0])
        cube([lid_x, lid_y, lid_t]);

    // Lip – hollow rectangular wall sitting on top of the plate
    translate([0, 0, lid_t])
        difference() {
            // Outer lip block
            translate([-lip_ox / 2, -lip_oy / 2, 0])
                cube([lip_ox, lip_oy, lip_h]);

            // Inner cutout – extends 0.01 mm past top and bottom
            translate([-lip_ox / 2 + lip_t,
                       -lip_oy / 2 + lip_t,
                       -0.01])
                cube([lip_ox - 2 * lip_t,
                      lip_oy - 2 * lip_t,
                      lip_h + 0.02]);
        }
}

// ============================================================
// Place both parts side by side with 10 mm gap
// ============================================================
// Box centred at origin
box();

// Lid on the +X side, gap measured between nearest edges
translate([box_x / 2 + gap + lid_x / 2, 0, 0])
    lid();