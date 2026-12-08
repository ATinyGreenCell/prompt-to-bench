// ---- Dimensions (mm) ----
plate_thickness = 1.5;   // Z thickness of the comb
spine_length    = 70;    // X length of the back bar
spine_width     = 12;    // Y width of the back bar
tooth_width     = 5.0;   // X width of each tooth
tooth_length    = 12;    // Y length of each tooth (protrusion)
tooth_gap       = 1.5;   // Y gap between neighbouring teeth
num_teeth       = 10;    // number of teeth

$fn = 64;

// ---- Derived values ----
// Total X span occupied by the row of teeth
teeth_span = num_teeth * tooth_width + (num_teeth - 1) * tooth_gap;

// X offset from centre to the left edge of the first tooth
teeth_start_x = -teeth_span / 2;

// ---- Build the comb ----
union() {
    // Spine (back bar) – centred on origin in X, top edge at Y = +spine_width/2
    translate([0, 0, 0])
        cube([spine_length, spine_width, plate_thickness], center = false)
            ; // placeholder – replaced below
    // We use a centred spine:
}

// Rebuild with proper centring
// Spine centred on origin in X and Y
translate([-spine_length / 2, -spine_width / 2, 0])
    cube([spine_length, spine_width, plate_thickness]);

// Teeth hang from the -Y edge of the spine
for (i = [0 : num_teeth - 1]) {
    translate([
        teeth_start_x + i * (tooth_width + tooth_gap),  // X position of tooth left edge
        -spine_width / 2 - tooth_length,                 // Y start (bottom of tooth)
        0                                                // Z = 0 (on bed)
    ])
        cube([tooth_width, tooth_length, plate_thickness]);
}