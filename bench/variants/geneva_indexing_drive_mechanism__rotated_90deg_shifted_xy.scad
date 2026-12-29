// Geneva Intermittent Indexing Drive Mechanism (3-Body 4-Slot Maltese-Cross Assembled Indexing Pose)
// Body 1: Dual-bearing baseplate with 4x M4 mounting holes & two stepped journal bosses (z = 0.0 .. 18.0 mm)
// Body 2: 4-slot Maltese-cross driven Geneva wheel with 4 concave locking crescents (z = 8.0 .. 16.0 mm)
// Body 3: Eccentric drive crank with integral relieved locking disc & downward drive pin (z = 8.0 .. 22.0 mm)
// SPDX-License-Identifier: CERN-OHL-P-2.0

// --- Shared 4-Slot Geneva Kinematics ---
// Exact center distance C = R_crank / sin(pi/4) = R_crank * sqrt(2)
n_slots = 4;                        // 4-slot (90 deg indexing) Maltese-cross Geneva wheel
r_crank = 30.0;                     // Crank drive-pin radius from O1 (mm)
center_dist = r_crank * sqrt(2);    // Exact center distance C = 42.426407 mm
x_crank = -center_dist / 2;         // Drive crank axis O1 x-coordinate (-21.2132 mm)
x_wheel = +center_dist / 2;         // Driven Geneva wheel axis O2 x-coordinate (+21.2132 mm)

// --- Body 1: Dual-Bearing Baseplate ---
base_l = 120.0;                     // Baseplate length along X (mm)
base_w = 72.0;                      // Baseplate width along Y (mm)
base_r = 6.0;                       // Baseplate corner fillet radius (mm)
base_h = 5.0;                       // Baseplate thickness (z = 0.0 .. 5.0 mm)
mount_dx = 52.0;                    // Corner M4 mounting hole X offset (+-52.0 mm)
mount_dy = 28.0;                    // Corner M4 mounting hole Y offset (+-28.0 mm)
mount_hole_d = 4.4;                 // M4 clearance through-hole diameter (mm)
shoulder_d = 16.0;                  // Stepped bearing boss lower thrust collar OD (z = 5.0 .. 7.0 mm)
shoulder_z1 = 7.0;                  // Top of lower thrust collar (1.0 mm below wheels at z = 8.0)
post_d = 9.0;                       // Upper bearing journal post OD (z = 7.0 .. 18.0 mm)
post_z1 = 18.0;                     // Top of bearing journal posts
post_bore_d = 4.2;                  // Concentric M4 retention through-bore in each boss (z = 0.0 .. 18.0 mm)

// --- Body 2: 4-Slot Maltese-Cross Driven Geneva Wheel ---
wheel_z0 = 8.0;                     // Bottom z of wheel and locking disc (1.0 mm above thrust shoulder)
wheel_h = 8.0;                      // Axial thickness of wheel and locking disc (z = 8.0 .. 16.0 mm)
wheel_z1 = wheel_z0 + wheel_h;      // Top z = 16.0 mm
r_wheel = 30.0;                     // Outer wheel radius (OD = 60.0 mm)
bearing_bore_d = 10.0;              // Central bearing through-bore (0.50 mm radial clearance on 9.0 mm post)
pin_d = 6.0;                        // Drive pin diameter (mm)
slot_clearance = 0.50;              // Radial pin-to-slot side clearance per flank (mm)
slot_w = pin_d + 2 * slot_clearance;// Slot width = 7.0 mm
slot_inner_r = 11.4;                // Radial distance from O2 to inner semicircular slot center (mm)
r_lock = 17.0;                      // Locking disc outer radius on crank (OD = 34.0 mm)
lock_clearance = 0.60;              // Uniform radial locking-arc tangency clearance (mm)
r_crescent = r_lock + lock_clearance; // Concave locking crescent cutout radius = 17.60 mm

// --- Body 3: Eccentric Drive Crank with Locking Disc & Drive Pin ---
r_relief = r_wheel + lock_clearance;// Concave relief cutout radius on locking disc = 30.60 mm (0.60 mm clearance to wheel)
crank_hub_d = 18.0;                 // Central crank hub OD bridging locking disc to crank arm (z = 8.0 .. 22.0)
arm_z0 = 17.0;                      // Bottom z of upper crank arm (1.0 mm axial clearance above wheel z = 16.0)
arm_h = 5.0;                        // Upper crank arm thickness (z = 17.0 .. 22.0 mm)
arm_z1 = arm_z0 + arm_h;            // Top z = 22.0 mm
pin_boss_d = 12.0;                  // Outer boss diameter at drive-pin end of crank arm (mm)
pin_z0 = 8.5;                       // Bottom z of downward drive pin (3.5 mm above baseplate z = 5.0)

eps = 0.2;
$fn = 84;

module rounded_rect_2d(l, w, r) {
    hull() {
        for (sx = [-1, 1], sy = [-1, 1])
            translate([sx * (l / 2 - r), sy * (w / 2 - r)])
                circle(r = r, $fn = 48);
    }
}

module dual_bearing_baseplate(c_dist = center_dist) {
    xc = -c_dist / 2;
    xw = +c_dist / 2;
    difference() {
        union() {
            // Flat baseplate with rounded corners (z = 0.0 .. 5.0)
            linear_extrude(height = base_h)
                rounded_rect_2d(base_l, base_w, base_r);
            // Two stepped cylindrical bearing bosses at O1 and O2
            for (x0 = [xc, xw]) {
                translate([x0, 0, base_h - eps])
                    cylinder(d = shoulder_d, h = (shoulder_z1 - base_h) + eps, $fn = 72);
                translate([x0, 0, shoulder_z1 - eps])
                    cylinder(d = post_d, h = (post_z1 - shoulder_z1) + eps, $fn = 60);
            }
        }
        // Four M4 corner mounting through-holes
        for (sx = [-1, 1], sy = [-1, 1])
            translate([sx * mount_dx, sy * mount_dy, -eps])
                cylinder(d = mount_hole_d, h = base_h + 2 * eps, $fn = 48);
        // Two concentric M4 retention through-bores through the bearing bosses
        for (x0 = [xc, xw])
            translate([x0, 0, -eps])
                cylinder(d = post_bore_d, h = post_z1 + 2 * eps, $fn = 48);
    }
}

module geneva_wheel(c_dist = center_dist, slots = n_slots, s_w = slot_w,
                    include_crescents = true, rot_deg = 0) {
    xw = +c_dist / 2;
    translate([xw, 0, wheel_z0])
        rotate([0, 0, rot_deg])
            linear_extrude(height = wheel_h, convexity = 10)
                difference() {
                    circle(r = r_wheel, $fn = 120);
                    // Concentric 10.0 mm bearing bore
                    circle(d = bearing_bore_d, $fn = 60);
                    // Radial U-slots at 0, 90, 180, 270 deg (for slots = 4)
                    for (k = [0 : slots - 1]) {
                        rotate(k * 360 / slots)
                            hull() {
                                translate([slot_inner_r, 0]) circle(d = s_w, $fn = 48);
                                translate([r_wheel + s_w, 0]) circle(d = s_w, $fn = 48);
                            }
                    }
                    // Four concave circular locking crescent cutouts centered at distance C
                    if (include_crescents) {
                        for (k = [0 : slots - 1]) {
                            ang = (k + 0.5) * (360 / slots);
                            translate([c_dist * cos(ang), c_dist * sin(ang)])
                                circle(r = r_crescent, $fn = 96);
                        }
                    }
                }
}

module drive_crank(c_dist = center_dist, include_relief = true, include_pin = true) {
    xc = -c_dist / 2;
    xw = +c_dist / 2;
    difference() {
        union() {
            // Lower integral locking disc (z = 8.0 .. 16.0) with concave indexing relief cutout
            translate([0, 0, wheel_z0])
                linear_extrude(height = wheel_h, convexity = 6)
                    difference() {
                        translate([xc, 0]) circle(r = r_lock, $fn = 96);
                        if (include_relief)
                            translate([xw, 0]) circle(r = r_relief, $fn = 120);
                    }
            // Central cylindrical crank hub bridging locking disc to upper arm (z = 8.0 .. 22.0)
            translate([xc, 0, wheel_z0])
                cylinder(d = crank_hub_d, h = arm_z1 - wheel_z0, $fn = 72);
            // Upper eccentric crank arm (z = 17.0 .. 22.0) spanning O1 to drive pin at O1 + (R_crank, 0)
            translate([0, 0, arm_z0])
                linear_extrude(height = arm_h, convexity = 4)
                    hull() {
                        translate([xc, 0]) circle(d = crank_hub_d, $fn = 72);
                        translate([xc + r_crank, 0]) circle(d = pin_boss_d, $fn = 60);
                    }
            // Integral downward drive pin descending into the Geneva wheel -X slot (z = 8.5 .. 17.2)
            if (include_pin)
                translate([xc + r_crank, 0, pin_z0])
                    cylinder(d = pin_d, h = (arm_z0 - pin_z0) + eps, $fn = 60);
        }
        // Central 10.0 mm bearing through-bore at O1
        translate([xc, 0, wheel_z0 - eps])
            cylinder(d = bearing_bore_d, h = (arm_z1 - wheel_z0) + 2 * eps, $fn = 60);
    }
}

// Assemble all 3 strictly separate bodies (rotated 90 deg CCW about Z, shifted XY)
translate([-14.0, 9.0, 0]) rotate([0, 0, 90]) {
    dual_bearing_baseplate();
    geneva_wheel();
    drive_crank();
}
