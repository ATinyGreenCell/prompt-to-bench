// Maxwell kinematic coupling baseplate (three radial 90-degree V-grooves)
// Category: hardware. Precision 3-groove Maxwell kinematic base (72 mm OD, 14 mm
// tall) for repeatable optical/instrument mounting on three 10 mm steel bearing
// balls: central 16 mm through-bore with a 2 mm x 45-degree top chamfered
// locating seat (widening to 20 mm at z = 14), three symmetric radial 90-degree
// V-grooves at 0, 120 and 240 degrees starting at r = 14 mm with apex at z = 8
// (opening to 12 mm wide at z = 14 and exiting the outer rim), and three
// counterbored M4 mounting holes on a 50 mm bolt circle at 60, 180 and 300
// degrees (4.5 mm through-bore, 8.0 mm counterbore 5.0 mm deep from the top).
// Print: PETG or PLA, flat on the bed (z = 0), 0.15 mm layers, 4 perimeters,
// no supports required (all V-groove and chamfer flanks are at 45 degrees).
// SPDX-License-Identifier: CERN-OHL-P-2.0

/* [Outer body] */
// outer diameter of the coupling base
base_d = 72; // 0.1
// total height of the base
base_h = 14; // 0.1

/* [Central bore and chamfered locating seat] */
// central through-bore diameter
bore_d = 16; // 0.1
// 45-degree top chamfer depth (radial and axial) around central bore
chamfer_d = 2; // 0.1

/* [Radial V-grooves] */
// radial start distance of the three V-grooves from the Z axis
groove_r_in = 14; // 0.1
// V-groove depth below the top face (90-degree included angle => top width = 2 * depth)
groove_depth = 6; // 0.1

/* [Mounting bolt circle] */
// bolt circle diameter for the three M4 mounting holes (midway between grooves)
bolt_circle_d = 50; // 0.1
// M4 clearance through-bore diameter (ISO 4762)
bolt_d = 4.5; // 0.1
// M4 socket-head counterbore diameter
cbore_d = 8.0; // 0.1
// counterbore depth from the top face
cbore_depth = 5.0; // 0.1

/* [Hidden] */
eps = 0.01;
z_apex = base_h - groove_depth;   // 8.0 mm
z_chamfer = base_h - chamfer_d;   // 12.0 mm
z_cbore = base_h - cbore_depth;   // 9.0 mm

module v_groove_cutter() {
    // 90-degree included V-prism running radially from x = groove_r_in past outer rim;
    // extends 1 mm above base_h (half-width groove_depth + 1) to avoid coplanar top faces
    w_ov = groove_depth + 1;
    len_r = base_d / 2 - groove_r_in + 4;
    translate([groove_r_in, 0, 0])
        rotate([90, 0, 90])
            linear_extrude(len_r)
                polygon([
                    [0, z_apex],
                    [w_ov, base_h + 1],
                    [-w_ov, base_h + 1]
                ]);
}

difference() {
    cylinder(d = base_d, h = base_h, $fn = 120);

    // central through-bore
    translate([0, 0, -1])
        cylinder(d = bore_d, h = base_h + 2, $fn = 96);

    // 45-degree top chamfered locating seat (D = 16 at z = 12 to D = 20 at z = 14)
    translate([0, 0, z_chamfer])
        cylinder(d1 = bore_d, d2 = bore_d + 2 * (chamfer_d + 1), h = chamfer_d + 1, $fn = 96);

    // three radial 90-degree V-grooves at 0, 120 and 240 degrees
    for (a = [0, 120, 240])
        rotate([0, 0, a])
            v_groove_cutter();

    // three counterbored M4 mounting holes at 60, 180 and 300 degrees
    for (a = [60, 180, 300])
        rotate([0, 0, a])
            translate([bolt_circle_d / 2, 0, 0]) {
                translate([0, 0, -1])
                    cylinder(d = bolt_d, h = base_h + 2, $fn = 48);
                translate([0, 0, z_cbore])
                    cylinder(d = cbore_d, h = cbore_depth + 1, $fn = 64);
            }
}
