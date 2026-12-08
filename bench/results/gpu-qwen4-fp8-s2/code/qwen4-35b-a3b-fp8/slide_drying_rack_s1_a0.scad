// Drying rack for microscope slides

// --- Base block dimensions ---
base_length = 90;   // X dimension (mm)
base_width  = 45;   // Y dimension (mm)
base_height = 20;   // Z dimension (mm)

// --- Slot dimensions ---
slot_length = 77;   // X length of each slot (mm)
slot_width  = 1.6;  // Y width of each slot (mm)
slot_depth  = 10;   // Z depth of each slot (mm)

// --- Slot layout ---
num_slots   = 10;   // number of slots
slot_pitch  = 3.5;  // centre-to-centre spacing in Y (mm)

// --- Quality ---
$fn = 64;

// --- Derived values ---
// Total span from first slot centre to last slot centre
slot_span = (num_slots - 1) * slot_pitch;  // 31.5 mm

// --- Build the rack ---
difference() {
    // Solid base block centred on origin in X and Y, sitting on z=0
    translate([0, 0, base_height / 2])
        cube([base_length, base_width, base_height], center = true);

    // Cut 10 parallel slots into the top face
    for (i = [0 : num_slots - 1]) {
        // Y position of each slot centre, centred on the block
        y_pos = -slot_span / 2 + i * slot_pitch;

        // Slot runs along X, centred in X, open at top
        // Extend 1 mm above top face to avoid coplanar faces
        translate([0, y_pos, base_height - slot_depth / 2 + 0.5])
            cube([slot_length, slot_width, slot_depth + 1], center = true);
    }
}