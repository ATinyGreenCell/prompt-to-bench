// ============================================================
// Two-part electronics enclosure – prints side by side
// ============================================================

// ---- Box dimensions ----
box_x        = 70;    // outer X (mm)
box_y        = 50;    // outer Y (mm)
box_z        = 30;    // outer Z / height (mm)
wall         = 2;     // side-wall thickness (mm)
floor_t      = 2;     // floor thickness (mm)

// ---- Lid dimensions ----
lid_x        = 70;    // lid plate X (mm)
lid_y        = 50;    // lid plate Y (mm)
lid_t        = 2;     // lid plate thickness (mm)
lip_t        = 1.5;   // lip wall thickness (mm)
lip_h        = 4;     // lip height (mm)
lip_ox       = 65.6;  // lip outer X (mm)
lip_oy       = 45.6;  // lip outer Y (mm)

// ---- Layout ----
gap          = 10;    // gap between parts on bed (mm)

// ---- Quality ----
$fn          = 64;

// ============================================================
// Part 1 – Box (open top, rests on XY plane)
// ============================================================
module box() {
    difference() {
        // solid outer shell
        cube([box_x, box_y, box_z]);

        // interior cavity – extends 0.01 mm past the open top
        translate([wall, wall, floor_t])
            cube([box_x - 2 * wall,
                  box_y - 2 * wall,
                  box_z - floor_t + 0.01]);
    }
}

// ============================================================
// Part 2 – Lid (printed upside-down: plate on bed, lip up)
// ============================================================
module lid() {
    // plate
    cube([lid_x, lid_y, lid_t]);

    // rectangular lip centred on the plate
    translate([(lid_x - lip_ox) / 2,
               (lid_y - lip_oy) / 2,
               lid_t])
        difference() {
            cube([lip_ox, lip_oy, lip_h]);

            // hollow interior – extends 0.01 mm past the top
            translate([lip_t, lip_t, -0.01])
                cube([lip_ox - 2 * lip_t,
                      lip_oy - 2 * lip_t,
                      lip_h + 0.02]);
        }
}

// ============================================================
// Place both parts on the bed with a 10 mm gap
// ============================================================

// Box centred on origin
translate([-box_x / 2, -box_y / 2, 0])
    box();

// Lid on the +X side, starting 10 mm from the box edge
translate([box_x / 2 + gap, -lid_y / 2, 0])
    lid();