$fn = 64;

// Bore diameter (through-hole)
bore_d = 3;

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
total_h = barb8_count * barb8_h + collar_h + barb5_count * barb5_h;

// --- Build the solid body ---
difference() {
    union() {
        // 8 mm barb section: two sawtooth barbs
        for (i = [0 : barb8_count - 1]) {
            translate([0, 0, i * barb8_h])
                cylinder(h = barb8_h, d1 = barb8_bot_d, d2 = barb8_top_d);
        }

        // Collar
        translate([0, 0, barb8_count * barb8_h])
            cylinder(h = collar_h, d = collar_d);

        // 5 mm barb section: two sawtooth barbs
        for (i = [0 : barb5_count - 1]) {
            translate([0, 0, barb8_count * barb8_h + collar_h + i * barb5_h])
                cylinder(h = barb5_h, d1 = barb5_bot_d, d2 = barb5_top_d);
        }
    }

    // Bore through entire length (extends past both ends)
    translate([0, 0, -1])
        cylinder(h = total_h + 2, d = bore_d);
}