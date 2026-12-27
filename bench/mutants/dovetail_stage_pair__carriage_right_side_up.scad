// KNOWN-WRONG PART (must fail): carriage placed right-side up (channel opening down at z = 0) instead of upside down
// SPDX-License-Identifier: CERN-OHL-P-2.0

gap_y = 10; rail_len = 80; rail_base_w = 36; base_t = 6; dt_h = 6; dt_neck_w = 16; dt_top_w = 28;
car_len = 40; car_w = 40; deck_t = 7; clearance = 0.3;
eps = 0.01; car_cy = rail_base_w / 2 + gap_y + car_w / 2; rail_h = base_t + dt_h; car_h = deck_t + dt_h;

difference() {
    union() {
        translate([-rail_len / 2, -rail_base_w / 2, 0]) cube([rail_len, rail_base_w, base_t]);
        rotate([90, 0, 90]) linear_extrude(rail_len, center = true)
            polygon([[-dt_neck_w / 2, base_t - eps], [dt_neck_w / 2, base_t - eps],
                     [dt_top_w / 2, rail_h], [-dt_top_w / 2, rail_h]]);
    }
    for (x = [-25, 0, 25]) {
        translate([x, 0, -1]) cylinder(d = 4.5, h = base_t + 1 + eps, $fn = 48);
        translate([x, 0, base_t]) cylinder(d = 8.0, h = dt_h + 1, $fn = 64);
    }
}

// DEFECT: flipped upside down (right-side up on bed)
translate([0, car_cy, car_h]) mirror([0, 0, 1]) difference() {
    translate([-car_len / 2, -car_w / 2, 0]) cube([car_len, car_w, car_h]);
    rotate([90, 0, 90]) linear_extrude(car_len + 2, center = true)
        polygon([[-(dt_top_w + 2 * clearance) / 2, deck_t], [(dt_top_w + 2 * clearance) / 2, deck_t],
                 [(dt_neck_w + 2 * clearance) / 2, car_h + eps], [-(dt_neck_w + 2 * clearance) / 2, car_h + eps]]);
    for (sx = [-1, 1], sy = [-1, 1])
        translate([sx * 10, sy * 6, -1]) cylinder(d = 3.4, h = deck_t + 2, $fn = 48);
    translate([0, 0, deck_t + dt_h / 2]) rotate([-90, 0, 0]) cylinder(d = 3.6, h = car_w / 2 + 2, $fn = 48);
}
