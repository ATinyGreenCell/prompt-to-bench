// ============================================================
// Two-part electronics enclosure – prints side by side on bed
// ============================================================

// ---- Box dimensions ----
box_x = 70;          // outer X (mm)
box_y = 50;          // outer Y (mm)
box_z = 30;          // outer Z / height (mm)
wall  = 2;           // wall thickness (mm)
floor = 2;           // floor thickness (mm)

// ---- Lid dimensions ----
lid_x       = 70;    // lid plate X (mm)
lid_y       = 50;    // lid plate Y (mm)
lid_t       = 2;     // lid plate thickness (mm)
lip_t       = 1.5;   // lip wall thickness (mm)
lip_h       = 4;     // lip height (mm)
lip_ox      = 65.6;  // lip outer X (mm)
lip_oy      = 45.6;  // lip outer Y (mm)

// ---- Layout ----
gap = 10;            // gap between parts (mm)

// ---- Quality ----
$fn = 64;

// ============================================================
// Part 1 – Box (open top, rests on XY plane)
// ============================================================
module box() {
    difference() {
        // Outer shell
        cube([box_x, box_y, box_z]);
        // Inner cavity – extends 0.01 mm past the open top
        translate([wall, wall, floor])
            cube([box_x - 2 * wall,
                  box_y - 2 * wall,
                  box_z - floor + 0.01]);
    }
}

// ============================================================
// Part 2 – Lid (printed upside-down: plate on bed, lip up)
// ============================================================
module lid() {
    union() {
        // Flat plate sitting on the bed
        cube([lid_x, lid_y, lid_t]);

        // Rectangular lip ring centred on the plate
        translate([(lid_x - lip_ox) / 2,
                   (lid_y - lip_oy) / 2,
                   lid_t])
            difference() {
                // Outer block of lip
                cube([lip_ox, lip_oy, lip_h]);
                // Inner cutout – extends 0.01 mm past top and bottom
                translate([lip_t, lip_t, -0.01])
                    cube([lip_ox - 2 * lip_t,
                          lip_oy - 2 * lip_t,
                          lip_h + 0.02]);
            }
    }
}

// ============================================================
// Place both parts on the bed with a 10 mm gap
// ============================================================

// Box – centred on origin in X and Y
translate([-box_x / 2, -box_y / 2, 0])
    box();

// Lid – on the +X side, 10 mm gap from box edge
translate([box_x / 2 + gap, -lid_y / 2, 0])
    lid();