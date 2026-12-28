// Variant: rotated 30 degrees around Z; body built with rotate_extrude() and
// V-grooves cut with rotated 45-degree cubes instead of extruded polygons
rotate([0, 0, 30]) difference() {
    rotate_extrude($fn = 120)
        polygon([
            [8, 0],
            [36, 0],
            [36, 14],
            [10, 14],
            [8, 12]
        ]);

    // three 90-degree V-grooves formed by cubes rotated 45 degrees about X
    for (a = [0, 120, 240])
        rotate([0, 0, a])
            translate([14, 0, 8])
                rotate([45, 0, 0])
                    cube([26, 12, 12]);

    // three counterbored M4 mounting holes at 60-degree offset
    for (a = [60, 180, 300])
        rotate([0, 0, a]) translate([25, 0, 0]) {
            translate([0, 0, -1]) cylinder(d = 4.5, h = 16, $fn = 48);
            translate([0, 0, 9]) cylinder(d = 8.0, h = 6, $fn = 64);
        }
}
