/* 10-well agarose gel comb – flat on bed */

// --- Dimensions (mm) ---
spine_length   = 70;    // spine length along X
spine_width    = 12;    // spine width along Y
plate_thick    = 1.5;   // plate thickness (Z)

tooth_width    = 5.0;   // each tooth width along X
tooth_length   = 12;    // each tooth length along Y (−Y from spine edge)
tooth_gap      = 1.5;   // gap between adjacent teeth along X

num_teeth      = 10;    // number of teeth

$fn = 64;

// --- Derived values ---
// Total X span occupied by teeth + gaps
teeth_span = num_teeth * tooth_width + (num_teeth - 1) * tooth_gap;  // 63.5 mm

// --- Build the comb ---
union() {
    // Spine (back bar): centred on origin in X, top edge at Y = +spine_width/2
    translate([-spine_length / 2, -spine_width / 2, 0])
        cube([spine_length, spine_width, plate_thick]);

    // Teeth: hang from the −Y edge of the spine
    // First tooth left edge X position (centred row)
    x_start = -teeth_span / 2;

    for (i = [0 : num_teeth - 1]) {
        translate([
            x_start + i * (tooth_width + tooth_gap),   // X position of this tooth
            -spine_width / 2 - tooth_length,           // Y start (bottom of tooth)
            0
        ])
            cube([tooth_width, tooth_length, plate_thick]);
    }
}