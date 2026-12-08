$fn = 64;

// Bore diameter (through-hole)
bore_d = 3;

// --- 8 mm barb section (z = 0 to 20) ---
barb8_count = 2;          // number of barbs
barb8_h = 10;             // height of each barb
barb8_bot_d = 7.5;        // outer diameter at barb bottom
barb8_top_d = 9.5;        // outer diameter at barb top

// --- Collar section (z = 20 to 25) ---
collar_h = 5;             // collar height
collar_d = 12;            // collar diameter

// --- 5 mm barb section (z = 25 to 41) ---
barb5_count = 2;          // number of barbs
barb5_h = 8;              // height of each barb
barb5_bot_d = 6.5;        // outer diameter at barb bottom
barb5_top_d = 5.0;        // outer diameter at barb top

// Total length
total_h = barb8_count * barb8_h + collar_h + barb5_count * barb5_h;

// --- Build solid body ---
module barb_section(z_start, count, seg_h, d_bot, d_top) {
    for (i = [0 : count - 1]) {
        translate([0, 0, z_start + i * seg_h])
            cylinder(h = seg_h, d1 = d_bot, d2 = d_top);
    }
}

module hose_reducer() {
    difference() {
        union() {
            // 8 mm barb section: z = 0 to 20
            barb_section(0, barb8_count, barb8_h, barb8_bot_d, barb8_top_d);

            // Collar: z = 20 to 25
            translate([0, 0, barb8_count * barb8_h])
                cylinder(h = collar_h, d = collar_d);

            // 5 mm barb section: z = 25 to 41
            barb_section(barb8_count * barb8_h + collar_h,
                         barb5_count, barb5_h, barb5_bot_d, barb5_top_d);
        }

        // 3 mm through-bore (extends past both ends)
        translate([0, 0, -0.5])
            cylinder(h = total_h + 1, d = bore_d);
    }
}

hose_reducer();