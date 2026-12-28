// Variant: shifted off the origin (-18, +23), bosses assembled in stacked segments,
// and lightening pockets formed with cube + two cylinders instead of hull()
module pocket_cutter(h_cut) {
    union() {
        translate([17, 0, 0]) cylinder(d = 10, h = h_cut, $fn = 48);
        translate([24, 0, 0]) cylinder(d = 10, h = h_cut, $fn = 48);
        translate([17, -5, 0]) cube([7, 10, h_cut]);
    }
}

translate([-18, 23, 0]) difference() {
    union() {
        cylinder(d = 68, h = 5, $fn = 120);
        translate([0, 0, 19]) cylinder(d = 68, h = 5, $fn = 120);
        for (a = [0, 120, 240])
            rotate([0, 0, a]) translate([22, 0, 0]) {
                translate([0, 0, 4.99]) cylinder(d = 14, h = 14.02, $fn = 72);
                translate([0, 0, 23.99]) cylinder(d = 14, h = 2.01, $fn = 72);
            }
    }
    translate([0, 0, -1]) cylinder(d = 12, h = 28, $fn = 72);
    translate([0, -2, -1]) cube([7.8, 4, 28]);
    for (a = [0, 120, 240])
        rotate([0, 0, a]) translate([22, 0, -1]) cylinder(d = 6.2, h = 28, $fn = 48);
    for (a = [60, 180, 300])
        rotate([0, 0, a]) translate([0, 0, -1]) pocket_cutter(28);
}
