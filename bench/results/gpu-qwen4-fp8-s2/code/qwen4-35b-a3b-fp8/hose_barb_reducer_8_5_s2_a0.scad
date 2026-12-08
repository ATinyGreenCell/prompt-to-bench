$fn = 64;

// Bore diameter (through-hole)
bore_d = 3;       // mm

// --- 8 mm tubing barb section (z = 0 to 20) ---
barb8_count = 2;          // number of stacked barbs
barb8_h = 10;             // height of each barb (mm)
barb8_bot_d = 7.5;        // outer diameter at barb bottom (mm)
barb8_top_d = 9.5;        // outer diameter at barb top (mm)

// --- Collar section (z = 20 to 25) ---
collar_d = 12;            // collar outer diameter (mm)
collar_h = 5;             // collar height (mm)

// --- 5 mm tubing barb section (z = 25 to 41) ---
barb5_count = 2;          // number of stacked barbs
barb5_h = 8;              // height of each barb (mm)
barb5_bot_d = 6.5;        // outer diameter at barb bottom (mm)
barb5_top_d = 5.0;        // outer diameter at barb top (mm)

// Total length
total_h = barb8_count * barb8_h + collar_h + barb5_count * barb5_h; // 41 mm

// Extend bore past both ends to avoid coplanar faces
bore_ext = 1;

module barb_section(count, h, bot_d, top_d) {
    for (i = [0 : count - 1]) {
        translate([0, 0, i * h])
            cylinder(h = h, d1 = bot_d, d2 = top_d);
    }
}

difference() {
    union() {
        // 8 mm barb section: z = 0 to 20
        barb_section(barb8_count, barb8_h, barb8_bot_d, barb8_top_d);

        // Collar: z = 20 to 25
        translate([0, 0, barb8_count * barb8_h])
            cylinder(h = collar_h, d = collar_d);

        // 5 mm barb section: z = 25 to 41
        translate([0, 0, barb8_count * barb8_h + collar_h])
            barb_section(barb5_count, barb5_h, barb5_bot_d, barb5_top_d);
    }

    // 3 mm through-bore
    translate([0, 0, -bore_ext])
        cylinder(h = total_h + 2 * bore_ext, d = bore_d);
}