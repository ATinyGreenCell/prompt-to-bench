// Epicyclic Planetary Gearbox Stage (6-Body 3.375:1 Involute Assembled Meshing Pose)
// Body 1: 38-tooth internal Ring Gear housing with 4x M4 mounting holes (z = 0.0 .. 18.0 mm)
// Body 2: 16-tooth external Sun Gear with coaxial upper input hub & 8.0 mm D-flat bore (z = 6.0 .. 26.0 mm)
// Bodies 3-5: Three 11-tooth external Planet Gears at 0, 120, 240 deg on R_c = 27.0 mm (z = 6.0 .. 18.0 mm)
// Body 6: Planet Carrier plate with keyed 14.0 mm bore & 3 stepped journal pins with snap-ring grooves (z = 0.0 .. 22.0 mm)
// SPDX-License-Identifier: CERN-OHL-P-2.0

// --- Shared Involute Gear Kinematics (m = 2.0 mm, alpha = 20 deg, Z_s = 16, Z_p = 11, Z_r = 38) ---
// Coaxial tangency: Z_r = Z_s + 2*Z_p = 38; Assembly condition: (Z_r + Z_s) % 3 = 54 % 3 = 0
mod = 2.0;                  // Module (mm)
alpha = 20.0;               // Pressure angle (deg)
zs = 16;                    // Sun gear tooth count
zp = 11;                    // Planet gear tooth count
zr = 38;                    // Internal ring gear tooth count
n_planets = 3;              // Equally spaced planets at 0, 120, 240 deg
ha_factor = 0.85;           // Addendum factor (ha = 1.70 mm)
hd_factor = 1.25;           // Dedendum factor (hd = 2.50 mm; radial tip clearance = 0.80 mm)
backlash = 0.40;            // Circumferential flank thinning per gear (mm)
involute_steps = 8;         // Sampling steps along each involute flank

// --- Derived Pitch & Orbit Geometry ---
rs = mod * zs / 2;          // Sun pitch radius = 16.0 mm
rp = mod * zp / 2;          // Planet pitch radius = 11.0 mm
rr = mod * zr / 2;          // Ring pitch radius = 38.0 mm
rc = rs + rp;               // Planet carrier orbit radius = 27.0 mm (also rr - rp)

// --- Axial Stack-Up ---
carrier_h = 4.0;            // Carrier base plate thickness (z = 0.0 .. 4.0 mm)
pin_shoulder_h = 1.2;       // Stepped thrust shoulder height (z = 4.0 .. 5.2 mm)
gear_z0 = 6.0;              // Bottom of sun, planets, and internal ring teeth (0.8 mm above shoulders)
gear_h = 12.0;              // Gear face width (z = 6.0 .. 18.0 mm)
gear_z1 = gear_z0 + gear_h; // Top of ring housing & gears = 18.0 mm

// --- Body 1: Internal Ring Gear Housing ---
housing_od = 98.0;          // Outer housing diameter (mm)
housing_floor_id = 70.0;    // Lower carrier-register bore (z = 0.0 .. 4.0; 1.0 mm radial gap to 68 mm carrier)
housing_clear_id = 82.0;    // Smooth transition cavity (z = 4.0 .. 6.0)
mount_bcd = 90.0;           // 4x M4 mounting bolt circle diameter (R = 45.0 mm)
mount_hole_d = 4.4;         // M4 clearance through-hole diameter (mm)

// --- Body 2: Central Sun Gear + Input Hub ---
sun_hub_d = 20.0;           // Coaxial upper input hub OD (z = 18.0 .. 26.0 mm)
sun_z1 = 26.0;              // Top of sun input hub
sun_bore_d = 8.0;           // Central D-flat input through-bore diameter (mm)
sun_d_flat_x = 3.2;         // Flat chord on +X side (7.2 mm across flat)

// --- Bodies 3-5: Planet Gears ---
planet_bore_d = 10.0;       // Planet bearing bore diameter (0.50 mm radial clearance on 9.0 mm pin)

// --- Body 6: Planet Carrier with Stepped Journal Pins & Snap-Ring Grooves ---
carrier_od = 68.0;          // Carrier base plate OD (z = 0.0 .. 4.0 mm)
carrier_bore_d = 14.0;      // Central output shaft through-bore diameter (mm)
key_w = 5.0;                // DIN 6885-A keyway width along X (mm)
key_depth = 2.3;            // Radial keyway depth along +Y past bore wall (to y = +9.3 mm)
pin_shoulder_d = 13.0;      // Stepped lower thrust shoulder OD (z = 4.0 .. 5.2 mm)
pin_journal_d = 9.0;        // Main bearing journal OD (z = 5.2 .. 19.0 mm)
groove_z0 = 19.0;           // Snap-ring groove bottom z (1.0 mm above planet top z = 18.0)
groove_z1 = 20.4;           // Snap-ring groove top z (1.4 mm groove width)
groove_d = 7.0;             // Snap-ring groove root OD (1.0 mm radial depth)
pin_top_z = 22.0;           // Top of upper retention cap (z = 20.4 .. 22.0 mm, OD = 9.0 mm)

eps = 0.2;
$fn = 96;
PI = 3.141592653589793;

function rad2deg(r) = r * 180 / PI;
function deg2rad(d) = d * PI / 180;
function inv_deg(a_deg) = rad2deg(tan(a_deg) - deg2rad(a_deg));
function beta_deg(rho, rb) = rho <= rb ? 0 : rad2deg(sqrt((rho / rb) * (rho / rb) - 1)) - acos(rb / rho);

// External involute gear 2D polygon: tooth #0 centerline along +X (0 deg)
function ext_gear_pts(z_teeth, m_val = mod, a_deg = alpha, bl = backlash, n_s = involute_steps) =
    let (
        r_p = m_val * z_teeth / 2,
        r_b = r_p * cos(a_deg),
        r_a = r_p + ha_factor * m_val,
        r_f = r_p - hd_factor * m_val,
        r0 = max(r_b, r_f),
        pitch_d = 360 / z_teeth,
        half_p = rad2deg((PI * m_val / 2 - bl) / (2 * r_p)),
        inv_a = inv_deg(a_deg),
        root_ha = half_p + inv_a
    )
    [
        for (k = [0 : z_teeth - 1])
            let (tc = k * pitch_d)
            each concat(
                r_f < r_b ? [[r_f * cos(tc - root_ha), r_f * sin(tc - root_ha)]] : [],
                [for (s = [0 : n_s])
                    let (
                        rho = r0 + (r_a - r0) * (s / n_s),
                        ang = tc - (half_p + inv_a - beta_deg(rho, r_b))
                    )
                    [rho * cos(ang), rho * sin(ang)]
                ],
                [for (s = [n_s : -1 : 0])
                    let (
                        rho = r0 + (r_a - r0) * (s / n_s),
                        ang = tc + (half_p + inv_a - beta_deg(rho, r_b))
                    )
                    [rho * cos(ang), rho * sin(ang)]
                ],
                r_f < r_b ? [[r_f * cos(tc + root_ha), r_f * sin(tc + root_ha)]] : []
            )
    ];

// Internal ring gear cutout 2D polygon: tooth-space #0 centerline along +X (0 deg)
function int_ring_cutout_pts(z_teeth, m_val = mod, a_deg = alpha, bl = backlash, n_s = involute_steps) =
    let (
        r_p = m_val * z_teeth / 2,
        r_b = r_p * cos(a_deg),
        r_tip = r_p - ha_factor * m_val,
        r_root = r_p + hd_factor * m_val,
        pitch_d = 360 / z_teeth,
        half_sp = rad2deg((PI * m_val / 2 + bl) / (2 * r_p)),
        inv_a = inv_deg(a_deg)
    )
    [
        for (k = [0 : z_teeth - 1])
            let (sc = k * pitch_d)
            each concat(
                [for (s = [0 : n_s])
                    let (
                        rho = r_tip + (r_root - r_tip) * (s / n_s),
                        ang = sc - (half_sp + inv_a - beta_deg(rho, r_b))
                    )
                    [rho * cos(ang), rho * sin(ang)]
                ],
                [for (s = [n_s : -1 : 0])
                    let (
                        rho = r_tip + (r_root - r_tip) * (s / n_s),
                        ang = sc + (half_sp + inv_a - beta_deg(rho, r_b))
                    )
                    [rho * cos(ang), rho * sin(ang)]
                ]
            )
    ];

module ring_gear_housing(z_ring = zr) {
    difference() {
        cylinder(d = housing_od, h = gear_z1, $fn = 120);
        // Lower carrier-register bore (z = 0.0 .. 4.0)
        translate([0, 0, -eps])
            cylinder(d = housing_floor_id, h = carrier_h + 2 * eps, $fn = 96);
        // Smooth transition cavity (z = 4.0 .. 6.0)
        translate([0, 0, carrier_h])
            cylinder(d = housing_clear_id, h = (gear_z0 - carrier_h) + eps, $fn = 96);
        // Upper internal ring gear teeth cutout (z = 6.0 .. 18.0)
        translate([0, 0, gear_z0 - eps])
            linear_extrude(height = gear_h + 2 * eps, convexity = 10)
                polygon(points = int_ring_cutout_pts(z_ring));
        // Four M4 mounting through-holes on 90.0 mm BCD at 45, 135, 225, 315 deg
        for (i = [0 : 3]) {
            ang = 45 + i * 90;
            translate([(mount_bcd / 2) * cos(ang), (mount_bcd / 2) * sin(ang), -eps])
                cylinder(d = mount_hole_d, h = gear_z1 + 2 * eps, $fn = 48);
        }
    }
}

module sun_gear(include_d_flat = true) {
    difference() {
        union() {
            // 16-tooth involute sun gear (z = 6.0 .. 18.0)
            translate([0, 0, gear_z0])
                linear_extrude(height = gear_h, convexity = 10)
                    polygon(points = ext_gear_pts(zs));
            // Integral coaxial upper input hub (z = 18.0 .. 26.0)
            translate([0, 0, gear_z1 - eps])
                cylinder(d = sun_hub_d, h = (sun_z1 - gear_z1) + eps, $fn = 72);
        }
        // Central 8.0 mm D-flat input through-bore (flat at x = +3.2 mm)
        translate([0, 0, gear_z0 - eps])
            linear_extrude(height = (sun_z1 - gear_z0) + 2 * eps)
                difference() {
                    circle(d = sun_bore_d, $fn = 60);
                    if (include_d_flat)
                        translate([sun_d_flat_x, -sun_bore_d])
                            square([sun_bore_d, 2 * sun_bore_d]);
                }
    }
}

module planet_gear(theta_deg, phase_offset_deg = 0, use_exact_phase = true) {
    // Exact epicyclic meshing phase: phi_k = (1 + Z_s / Z_p) * theta_k
    phi_deg = (use_exact_phase ? (1 + zs / zp) * theta_deg : theta_deg) + phase_offset_deg;
    translate([rc * cos(theta_deg), rc * sin(theta_deg), gear_z0])
        rotate([0, 0, phi_deg])
            difference() {
                linear_extrude(height = gear_h, convexity = 10)
                    polygon(points = ext_gear_pts(zp));
                translate([0, 0, -eps])
                    cylinder(d = planet_bore_d, h = gear_h + 2 * eps, $fn = 60);
            }
}

module planet_carrier(include_shoulders = true, include_grooves = true, include_keyway = true) {
    difference() {
        union() {
            // Flat circular carrier base plate (z = 0.0 .. 4.0)
            cylinder(d = carrier_od, h = carrier_h, $fn = 108);
            // Three integral stepped journal pins at 0, 120, 240 deg on R_c = 27.0 mm
            for (k = [0 : n_planets - 1]) {
                ang = k * 360 / n_planets;
                translate([rc * cos(ang), rc * sin(ang), 0]) {
                    if (include_shoulders) {
                        // Lower stepped thrust shoulder (z = 4.0 .. 5.2)
                        translate([0, 0, carrier_h - eps])
                            cylinder(d = pin_shoulder_d, h = pin_shoulder_h + eps, $fn = 60);
                    }
                    // Main journal pin & retention cap (z = 4.0 .. 22.0)
                    if (include_grooves) {
                        translate([0, 0, carrier_h - eps])
                            cylinder(d = pin_journal_d, h = (groove_z0 - carrier_h) + eps, $fn = 60);
                        // Circumferential snap-ring groove neck (z = 19.0 .. 20.4, OD = 7.0)
                        translate([0, 0, groove_z0 - eps])
                            cylinder(d = groove_d, h = (groove_z1 - groove_z0) + 2 * eps, $fn = 60);
                        // Upper retention cap (z = 20.4 .. 22.0, OD = 9.0)
                        translate([0, 0, groove_z1])
                            cylinder(d = pin_journal_d, h = pin_top_z - groove_z1, $fn = 60);
                    } else {
                        translate([0, 0, carrier_h - eps])
                            cylinder(d = pin_journal_d, h = (pin_top_z - carrier_h) + eps, $fn = 60);
                    }
                }
            }
        }
        // Central 14.0 mm output shaft bore + DIN 6885-A 5.0 x 2.3 mm keyway along +Y
        translate([0, 0, -eps])
            linear_extrude(height = carrier_h + 2 * eps)
                union() {
                    circle(d = carrier_bore_d, $fn = 72);
                    if (include_keyway)
                        translate([-key_w / 2, 0])
                            square([key_w, carrier_bore_d / 2 + key_depth]);
                }
    }
}

// Assemble all 6 strictly separate bodies (rotated 90 deg CCW about Z, shifted XY)
translate([12.0, -9.0, 0]) rotate([0, 0, 90]) {
    ring_gear_housing();
    sun_gear();
    for (k = [0 : n_planets - 1])
        planet_gear(k * 360 / n_planets);
    planet_carrier();
}
