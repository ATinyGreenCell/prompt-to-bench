// Drying rack for 10 microscope slides (75 x 25 x 1 mm)

// --- Base block dimensions ---
block_length = 90;   // X dimension (mm)
block_width  = 45;   // Y dimension (mm)
block_height = 20;   // Z dimension (mm)

// --- Slot dimensions ---
slot_length  = 77;   // X length of each slot (mm)
slot_width   = 1.6;  // Y width of each slot (mm)
slot_depth   = 10;   // Z depth of each slot (mm)

// --- Slot layout ---
num_slots    = 10;   // number of slots
slot_spacing = 3.5;  // centre-to-centre distance in Y (mm)

// --- Quality ---
$fn = 64;

// --- Computed values ---
slot_group_span = (num_slots - 1) * slot_spacing; // total span from first to last slot centre

// --- Build the rack ---
difference() {
    // Solid base block centred on origin in X and Y, resting on XY plane
    translate([-block_length / 2, -block_width / 2, 0])
        cube([block_length, block_width, block_height]);

    // Cut 10 parallel slots into the top face
    for (i = [0 : num_slots - 1]) {
        // Y position of each slot centre, centred on origin
        y_pos = -slot_group_span / 2 + i * slot_spacing;

        // Slot runs along X, centred in X, open at top
        // Extend 1 mm past the top face to avoid coplanar surfaces
        translate([-slot_length / 2, y_pos - slot_width / 2, block_height - slot_depth])
            cube([slot_length, slot_width, slot_depth + 1]);
    }
}