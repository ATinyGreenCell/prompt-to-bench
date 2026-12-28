// Dual-plate planetary gear carrier cage (3-planet, 44 mm pitch circle)
// Category: hardware. Monolithic dual-plate epicyclic gear carrier (68 mm OD,
// 26 mm overall height): bottom plate (z = 0 to 5) and top plate (z = 19 to 24)
// separated by a 14 mm open gear cavity, rigidly joined by three full-height
// 14 mm OD planet-pin bosses at 0, 120 and 240 degrees on a 44 mm pitch circle
// (r = 22 mm) that protrude 2 mm above the top plate (z = 24 to 26) as thrust
// shoulders and carry concentric 6.2 mm planet-pin through-bores; a central
// 12 mm sun-shaft through-bore with a DIN 6885-A 4.0 x 1.8 mm radial keyway
// slot aligned toward the 0-degree planet-pin boss; and three 17 x 10 mm radial
// stadium weight-reduction lightening pockets through both plates at 60, 180
// and 300 degrees (end radii centred at r = 17 and r = 24 mm).
// Print: PETG or PLA, flat on the bed (z = 0), 0.2 mm layers, 4 perimeters
// (supports under top plate overhang between bosses when FDM printing).
// SPDX-License-Identifier: CERN-OHL-P-2.0

/* [Carrier plates] */
// outer diameter of bottom and top carrier plates
plate_d = 68; // 0.1
// thickness of each carrier plate
plate_t = 5; // 0.1
// clear axial cavity height between the two plates for the planet gears
cavity_h = 14; // 0.1

/* [Planet-pin bosses] */
// planet pitch circle diameter (three equally spaced bosses at 120 degrees)
pitch_d = 44; // 0.1
// outer diameter of each planet-pin boss column
boss_d = 14; // 0.1
// raised thrust shoulder height of each boss above the top plate
boss_protrusion = 2; // 0.1
// planet-pin through-bore diameter (6 mm dowel pin / M6 clearance)
pin_bore_d = 6.2; // 0.1

/* [Central sun-shaft keyed bore] */
// central sun-shaft through-bore diameter
sun_bore_d = 12; // 0.1
// DIN 6885-A keyway width (for 12 mm shaft)
key_w = 4.0; // 0.1
// DIN 6885-A radial keyway depth beyond bore wall
key_depth = 1.8; // 0.1

/* [Weight-reduction lightening pockets] */
// stadium pocket width (semicircular end diameter)
pocket_w = 10; // 0.1
// radial distance from Z axis to inner semicircle centre
pocket_r1 = 17; // 0.1
// radial distance from Z axis to outer semicircle centre
pocket_r2 = 24; // 0.1

/* [Hidden] */
eps = 0.01;
z_top_plate = plate_t + cavity_h;                      // 19.0 mm
plates_top_z = z_top_plate + plate_t;                  // 24.0 mm
total_h = plates_top_z + boss_protrusion;              // 26.0 mm
pitch_r = pitch_d / 2;                                 // 22.0 mm

difference() {
    union() {
        // bottom carrier plate (z = 0 to 5)
        cylinder(d = plate_d, h = plate_t, $fn = 120);
        // top carrier plate (z = 19 to 24)
        translate([0, 0, z_top_plate])
            cylinder(d = plate_d, h = plate_t, $fn = 120);
        // three full-height cylindrical planet-pin bosses (z = 0 to 26)
        for (a = [0, 120, 240])
            rotate([0, 0, a])
                translate([pitch_r, 0, 0])
                    cylinder(d = boss_d, h = total_h, $fn = 72);
    }

    // central sun-shaft through-bore (12 mm) + DIN 6885-A keyway (4.0 x 1.8 mm along +X)
    translate([0, 0, -1])
        cylinder(d = sun_bore_d, h = total_h + 2, $fn = 72);
    translate([0, -key_w / 2, -1])
        cube([sun_bore_d / 2 + key_depth, key_w, total_h + 2]);

    // three concentric 6.2 mm planet-pin through-bores
    for (a = [0, 120, 240])
        rotate([0, 0, a])
            translate([pitch_r, 0, -1])
                cylinder(d = pin_bore_d, h = total_h + 2, $fn = 48);

    // three radial stadium lightening pockets through both plates at 60, 180 and 300 degrees
    for (a = [60, 180, 300])
        rotate([0, 0, a])
            hull() {
                translate([pocket_r1, 0, -1])
                    cylinder(d = pocket_w, h = total_h + 2, $fn = 48);
                translate([pocket_r2, 0, -1])
                    cylinder(d = pocket_w, h = total_h + 2, $fn = 48);
            }
}
