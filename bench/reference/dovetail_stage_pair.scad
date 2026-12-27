// Two-part 45-degree optical dovetail translation rail and sliding carriage
// Category: hardware. Print-together pair on the bed (z = 0) separated by a 10 mm
// gap in Y: (1) an 80 mm male 45-degree dovetail rail (12 mm tall) with three
// counterbored M4 centreline mounting holes recessed below the sliding face;
// (2) a 40 mm female dovetail carriage (13 mm tall, 7 mm deck) printed upside down
// with 0.3 mm per-side horizontal clearance (0.212 mm normal), four M3 deck
// through-holes and a single-sided horizontal M4 locking-screw bore through the
// +Y side wall.
// Print: PETG or PLA, both parts flat on the bed (z = 0), 0.15-0.2 mm layers,
// 4 perimeters, no supports required (45-degree dovetail flanks).
// SPDX-License-Identifier: CERN-OHL-P-2.0

/* [Layout] */
// gap in Y between the rail and the carriage
gap_y = 10; // 0.1

/* [Male dovetail rail] */
// rail length (X), base width (Y), base thickness (Z)
rail_len = 80; // 0.1
rail_base_w = 36; // 0.1
base_t = 6; // 0.1
// male 45-degree dovetail height, neck width (at z = base_t), and top width
dt_h = 6; // 0.1
dt_neck_w = 16; // 0.1
dt_top_w = dt_neck_w + 2 * dt_h; // 28 mm at 45 deg
// three counterbored M4 mounting holes along y = 0
rail_hole_xs = [-25, 0, 25];
rail_screw_d = 4.5; // 0.1
rail_cbore_d = 8.0; // 0.1

/* [Female dovetail carriage] */
// carriage length (X), outer width (Y), and deck thickness (Z); printed upside down
car_len = 40; // 0.1
car_w = 40; // 0.1
deck_t = 7; // 0.1
// horizontal clearance per side between male rail and female channel
clearance = 0.3; // 0.05
// four M3 deck through-holes (X and Y spacing centred on carriage)
car_hole_dx = 20; // 0.1
car_hole_dy = 12; // 0.1
car_screw_d = 3.4; // 0.1
// horizontal M4 locking-screw bore diameter through +Y wall at mid-dovetail height
lock_d = 3.6; // 0.1

/* [Hidden] */
eps = 0.01;
car_cy = rail_base_w / 2 + gap_y + car_w / 2; // 18 + 10 + 20 = 48 mm
rail_h = base_t + dt_h;                       // 12 mm
car_h = deck_t + dt_h;                        // 13 mm

module rail() {
    difference() {
        union() {
            translate([-rail_len / 2, -rail_base_w / 2, 0])
                cube([rail_len, rail_base_w, base_t]);
            rotate([90, 0, 90])
                linear_extrude(rail_len, center = true)
                    polygon([
                        [-dt_neck_w / 2, base_t - eps],
                        [ dt_neck_w / 2, base_t - eps],
                        [ dt_top_w / 2,  rail_h],
                        [-dt_top_w / 2,  rail_h]
                    ]);
        }
        for (x = rail_hole_xs) {
            translate([x, 0, -1])
                cylinder(d = rail_screw_d, h = base_t + 1 + eps, $fn = 48);
            translate([x, 0, base_t])
                cylinder(d = rail_cbore_d, h = dt_h + 1, $fn = 64);
        }
    }
}

module carriage() {
    chan_bot_w = dt_top_w + 2 * clearance;  // 28.6 mm at z = 7
    chan_top_w = dt_neck_w + 2 * clearance; // 16.6 mm at z = 13
    translate([0, car_cy, 0]) difference() {
        translate([-car_len / 2, -car_w / 2, 0])
            cube([car_len, car_w, car_h]);
        // female 45-degree dovetail channel open upward from z = deck_t to car_h
        rotate([90, 0, 90])
            linear_extrude(car_len + 2, center = true)
                polygon([
                    [-chan_bot_w / 2, deck_t],
                    [ chan_bot_w / 2, deck_t],
                    [ chan_top_w / 2, car_h + eps],
                    [-chan_top_w / 2, car_h + eps]
                ]);
        // four M3 deck through-holes
        for (sx = [-1, 1], sy = [-1, 1])
            translate([sx * car_hole_dx / 2, sy * car_hole_dy / 2, -1])
                cylinder(d = car_screw_d, h = deck_t + 2, $fn = 48);
        // horizontal M4 locking-screw bore through +Y side wall only (z = 10)
        translate([0, 0, deck_t + dt_h / 2])
            rotate([-90, 0, 0])
                cylinder(d = lock_d, h = car_w / 2 + 2, $fn = 48);
    }
}

rail();
carriage();
