// Drying rack for microscope slides
// Base block dimensions
block_length = 90;   // X dimension (mm)
block_width  = 45;   // Y dimension (mm)
block_height = 20;   // Z dimension (mm)

// Slot dimensions
slot_length = 77;    // X dimension of each slot (mm)
slot_width  = 1.6;   // Y dimension of each slot (mm)
slot_depth  = 10;    // Z depth of each slot (mm)

// Slot layout
num_slots   = 10;    // number of slots
slot_pitch  = 3.5;   // centre-to-centre spacing in Y (mm)

$fn = 64;

// Total span of the slot group in Y
slot_span = (num_slots - 1) * slot_pitch;

difference() {
    // Solid base block, centred on origin in X and Y, sitting on XY plane
    translate([-block_length / 2, -block_width / 2, 0])
        cube([block_length, block_width, block_height]);

    // Cut 10 parallel slots into the top face
    for (i = [0 : num_slots - 1]) {
        // Y position of slot centre, relative to block centre
        y_pos = -slot_span / 2 + i * slot_pitch;

        // Slot runs along X, centred in X; extends 1 mm above top face to avoid coplanar faces
        translate([-slot_length / 2, y_pos - slot_width / 2, block_height - slot_depth])
            cube([slot_length, slot_width, slot_depth + 1]);
    }
}