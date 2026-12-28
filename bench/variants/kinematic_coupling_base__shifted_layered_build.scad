// Variant: shifted off the origin (+27, -19) and constructed from stacked
// cylinders with explicit polyhedron V-groove wedges
module v_wedge() {
    polyhedron(
        points = [
            [14,  0,  8], [40,  0,  8],
            [14,  7, 15], [40,  7, 15],
            [14, -7, 15], [40, -7, 15]
        ],
        faces = [
            [0, 2, 4],       // inner vertical end at r = 14
            [1, 5, 3],       // outer end at r = 40
            [0, 1, 3, 2],    // +Y 45-degree flank
            [0, 4, 5, 1],    // -Y 45-degree flank
            [2, 3, 5, 4]     // top overshoot face at z = 15
        ]
    );
}

translate([27, -19, 0]) difference() {
    union() {
        cylinder(d = 72, h = 8, $fn = 120);
        translate([0, 0, 7.99]) cylinder(d = 72, h = 6.01, $fn = 120);
    }
    translate([0, 0, -1]) cylinder(d = 16, h = 16, $fn = 96);
    translate([0, 0, 12]) cylinder(d1 = 16, d2 = 22, h = 3, $fn = 96);
    for (a = [0, 120, 240])
        rotate([0, 0, a]) v_wedge();
    for (a = [60, 180, 300])
        rotate([0, 0, a]) translate([25, 0, 0]) {
            translate([0, 0, -1]) cylinder(d = 4.5, h = 16, $fn = 48);
            translate([0, 0, 9]) cylinder(d = 8.0, h = 6, $fn = 64);
        }
}
