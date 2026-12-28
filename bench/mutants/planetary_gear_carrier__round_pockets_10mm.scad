// Mutant: replaces the 17 x 10 mm radial stadium pockets with simple 10 mm round holes
difference() {
    union() {
        cylinder(d = 68, h = 5, $fn = 120);
        translate([0, 0, 19]) cylinder(d = 68, h = 5, $fn = 120);
        for (a = [0, 120, 240])
            rotate([0, 0, a]) translate([22, 0, 0]) cylinder(d = 14, h = 26, $fn = 72);
    }
    translate([0, 0, -1]) cylinder(d = 12, h = 28, $fn = 72);
    translate([0, -2, -1]) cube([7.8, 4, 28]);
    for (a = [0, 120, 240])
        rotate([0, 0, a]) translate([22, 0, -1]) cylinder(d = 6.2, h = 28, $fn = 48);
    for (a = [60, 180, 300])
        rotate([0, 0, a]) translate([20.5, 0, -1]) cylinder(d = 10, h = 28, $fn = 48);
}
