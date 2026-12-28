// Mutant: omits the 2 mm x 45-degree top chamfered locating seat around the central bore
base_d = 72; base_h = 14; bore_d = 16;
groove_r_in = 14; groove_depth = 6;
bolt_circle_d = 50; bolt_d = 4.5; cbore_d = 8.0; cbore_depth = 5.0;

difference() {
    cylinder(d = base_d, h = base_h, $fn = 120);
    translate([0, 0, -1]) cylinder(d = bore_d, h = base_h + 2, $fn = 96);
    for (a = [0, 120, 240])
        rotate([0, 0, a])
            translate([groove_r_in, 0, 0]) rotate([90, 0, 90])
                linear_extrude(base_d / 2 - groove_r_in + 4)
                    polygon([[0, base_h - groove_depth], [groove_depth + 1, base_h + 1], [-(groove_depth + 1), base_h + 1]]);
    for (a = [60, 180, 300])
        rotate([0, 0, a]) translate([bolt_circle_d / 2, 0, 0]) {
            translate([0, 0, -1]) cylinder(d = bolt_d, h = base_h + 2, $fn = 48);
            translate([0, 0, base_h - cbore_depth]) cylinder(d = cbore_d, h = cbore_depth + 1, $fn = 64);
        }
}
