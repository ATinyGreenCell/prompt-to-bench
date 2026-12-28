// Variant: rotated 30 degrees around Z and built from 2-D linear_extrude() profiles
module carrier_plate_2d() {
    difference() {
        circle(d = 68, $fn = 120);
        union() {
            circle(d = 12, $fn = 72);
            translate([0, -2]) square([7.8, 4]);
        }
        for (a = [0, 120, 240])
            rotate(a) translate([22, 0]) circle(d = 6.2, $fn = 48);
        for (a = [60, 180, 300])
            rotate(a) hull() {
                translate([17, 0]) circle(d = 10, $fn = 48);
                translate([24, 0]) circle(d = 10, $fn = 48);
            }
    }
}

module bosses_2d() {
    for (a = [0, 120, 240])
        rotate(a) translate([22, 0])
            difference() {
                circle(d = 14, $fn = 72);
                circle(d = 6.2, $fn = 48);
            }
}

rotate([0, 0, 30]) union() {
    linear_extrude(5) carrier_plate_2d();
    translate([0, 0, 19]) linear_extrude(5) carrier_plate_2d();
    translate([0, 0, 4.99]) linear_extrude(14.02) bosses_2d();
    translate([0, 0, 23.99]) linear_extrude(2.01) bosses_2d();
}
