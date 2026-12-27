// KNOWN-WRONG PART (must fail): vertical flexure split cuts all the way down to z = 0 instead of stopping at z = 10
// SPDX-License-Identifier: CERN-OHL-P-2.0

base = [60, 28, 6];
slot_w = 6.4;
slot_len = 10;
slot_x = 21;
barrel_od = 24;
barrel_h = 44;
post_bore_d = 13.1;
bottom_bore_d = 6.4;
lug_w = 18;
lug_y = 24;
lug_h = 36;
split_w = 2.4;
split_z = 0; // DEFECT: should be 10
clamp_y = 18;
clamp_z = 26;
clamp_d = 4.4;
cbore_d = 7.6;
cbore_depth = 4.0;
nut_af = 7.2;
nut_depth = 3.5;

eps = 0.01;
nut_circ_d = nut_af / cos(30);

module stadium_slot(w, len, h) {
    hull() {
        for (sx = [-1, 1])
            translate([sx * (len - w) / 2, 0, 0])
                cylinder(d = w, h = h, $fn = 48);
    }
}

difference() {
    union() {
        translate([-base.x / 2, -base.y / 2, 0]) cube(base);
        cylinder(d = barrel_od, h = barrel_h, $fn = 96);
        translate([-lug_w / 2, 0, 0]) cube([lug_w, lug_y, lug_h]);
    }
    translate([0, 0, -1]) cylinder(d = bottom_bore_d, h = base.z + 1 + eps, $fn = 64);
    translate([0, 0, base.z]) cylinder(d = post_bore_d, h = barrel_h - base.z + 1, $fn = 96);
    for (sx = [-1, 1])
        translate([sx * slot_x, 0, -1]) stadium_slot(slot_w, slot_len, base.z + 2);
    translate([-split_w / 2, 0, split_z - 1])
        cube([split_w, lug_y + 2, barrel_h - split_z + 3]);
    translate([-lug_w / 2 - 1, clamp_y, clamp_z])
        rotate([0, 90, 0]) cylinder(d = clamp_d, h = lug_w + 2, $fn = 48);
    translate([lug_w / 2 - cbore_depth, clamp_y, clamp_z])
        rotate([0, 90, 0]) cylinder(d = cbore_d, h = cbore_depth + 1, $fn = 64);
    translate([-lug_w / 2 - 1, clamp_y, clamp_z])
        rotate([0, 90, 0]) rotate([0, 0, 30]) cylinder(d = nut_circ_d, h = nut_depth + 1, $fn = 6);
}
