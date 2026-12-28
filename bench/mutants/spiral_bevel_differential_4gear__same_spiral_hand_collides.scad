// 4-body asymmetric spiral bevel gear differential (Zs=18 at 56.31 deg, Zp=12 at 33.69 deg)
// Category: hardware. Four strictly separate, non-touching, simultaneously
// meshing spiral conical bevel gears sharing the exact same 3D pitch-cone apex
// P = (0, 0, 22.080 mm) with scaled opposite spiral hands from heel
// (A0 = 21.633 mm) to toe (Ai = 14.633 mm):
//   - Two Side Spiral Bevel Gears (Body 1 Bottom on -Z resting flat on z = 0,
//     Body 2 Top on +Z rotated 180 deg about Y around P): Z_s = 18 teeth,
//     m = 2.0 mm, gamma_s = atan(18/12) = 56.310 deg, CCW (+16.0 deg) spiral
//     from heel to toe in local gear frame, 20 x 8 mm rear hub, 8.0 mm keyed
//     shaft bore (DIN 6885-A 3.0 x 1.4 mm keyway).
//   - Two Spider Pinion Spiral Bevel Gears (Body 3 Right on +X, Body 4 Left
//     on -X): Z_p = 12 teeth, m = 2.0 mm, gamma_p = atan(12/18) = 33.690 deg,
//     opposite CW (-24.0 deg = -16.0 * 18/12) spiral hand in local gear frame,
//     phase-shifted 15.0 deg (half pinion tooth) at heel, 14 x 6 mm rear hub,
//     6.0 mm axial bore.
// All 4 spiral bevel gears mesh simultaneously at all 4 conical mesh zones
// with zero contact anywhere in 3D space (bodies = 4).
// Print: PETG or PLA, 0.16 mm layers, 4 perimeters (print gears flat on hubs).
// SPDX-License-Identifier: CERN-OHL-P-2.0

/* [Spiral differential gearset parameters] */
// outer transverse module at heel (mm)
mod = 2.0; // 0.1
// side gear tooth count (2 side gears on -Z and +Z)
z_side = 18; // 1
// spider pinion tooth count (2 spider pinions on +X and -X)
z_pinion = 12; // 1
// pressure angle (degrees)
pressure_deg = 20.0; // 0.1
// face width along pitch cone (mm)
face_w = 7.0; // 0.1
// side gear total spiral twist angle from heel (A0) to toe (Ai) (degrees)
spiral_twist_deg = 16.0; // 0.5
// total tangential backlash clearance at heel pitch circle (mm)
backlash = 0.65; // 0.05
// extra radial tip clearance on addendum (mm)
tip_clear = 0.35; // 0.05

/* [Hubs and shaft bores] */
// side gear rear hub height behind heel root edge
side_hub_h = 8.0; // 0.1
// side gear rear hub outer diameter
side_hub_d = 20.0; // 0.1
// side gear central shaft through-bore diameter
side_bore_d = 8.0; // 0.1
// side gear DIN 6885-A keyway width
key_w = 3.0; // 0.1
// side gear DIN 6885-A keyway depth past bore wall
key_depth = 1.4; // 0.1
// spider pinion rear hub height behind heel root edge
pinion_hub_h = 6.0; // 0.1
// spider pinion rear hub outer diameter
pinion_hub_d = 14.0; // 0.1
// spider pinion axial through-bore diameter
pinion_bore_d = 6.0; // 0.1

/* [Hidden] */
eps = 0.2;
$fn = 84;

rp_s = mod * z_side / 2;                         // 18.0 mm
rp_p = mod * z_pinion / 2;                       // 12.0 mm
gamma_s = atan(z_side / z_pinion);               // 56.3099 deg
gamma_p = atan(z_pinion / z_side);               // 33.6901 deg
A0 = sqrt(rp_s * rp_s + rp_p * rp_p);            // 21.6333 mm
Ai = A0 - face_w;                                // 14.6333 mm
s_toe = Ai / A0;                                 // 0.67643
addendum = mod - tip_clear;                      // 1.65 mm
dedendum = 1.25 * mod;                           // 2.50 mm
z_heel_s = side_hub_h + dedendum * sin(gamma_s); // 10.0801 mm
z_center = z_heel_s + rp_p;                      // 22.0801 mm

// Match spiral angle along mating pitch cones: pinion twist scales by rp_s / rp_p = 18/12 = 1.5
twist_side = spiral_twist_deg;                   // 16.0 deg
twist_pinion = spiral_twist_deg * (rp_s / rp_p); // 24.0 deg

function spiral_ring_pts(s, rp, gamma, dir, twist_deg) =
    let(
        phi_s = dir * twist_deg * (1.0 - s) / (1.0 - s_toe),
        z_h = -A0 * cos(gamma),
        us = [-dedendum - 0.5, -dedendum, -dedendum * 0.5, 0.0, addendum * 0.5, addendum],
        right = [
            for (u = us)
                let(
                    r_heel = rp + u * cos(gamma),
                    z_heel_u = z_h + u * sin(gamma),
                    w_half = max(0.16, (PI * mod / 4) - backlash / 4 - u * tan(pressure_deg)),
                    ang = phi_s - (w_half / rp) * (180 / PI),
                    r = s * r_heel,
                    z = s * z_heel_u
                )
                [r * cos(ang), r * sin(ang), z]
        ],
        left = [
            for (i = [len(us) - 1 : -1 : 0])
                let(
                    u = us[i],
                    r_heel = rp + u * cos(gamma),
                    z_heel_u = z_h + u * sin(gamma),
                    w_half = max(0.16, (PI * mod / 4) - backlash / 4 - u * tan(pressure_deg)),
                    ang = phi_s + (w_half / rp) * (180 / PI),
                    r = s * r_heel,
                    z = s * z_heel_u
                )
                [r * cos(ang), r * sin(ang), z]
        ]
    )
    concat(right, left);

module spiral_tooth_at_apex(rp, gamma, dir, twist_deg, n_stations = 10) {
    s_in = (Ai - 1.2) / A0;
    s_out = (A0 + 1.2) / A0;
    rings = [
        for (k = [0 : n_stations])
            spiral_ring_pts(s_in + (s_out - s_in) * k / n_stations, rp, gamma, dir, twist_deg)
    ];
    n = len(rings[0]);
    pts = [for (ring = rings) for (p = ring) p];
    side_faces = [
        for (k = [0 : n_stations - 1])
            let(b0 = k * n, b1 = (k + 1) * n)
            for (i = [0 : n - 1])
                let(j = (i + 1) % n)
                [b0 + i, b1 + i, b1 + j, b0 + j]
    ];
    cap_in = [[for (i = [0 : n - 1]) i]];
    b_last = n_stations * n;
    cap_out = [[for (i = [n - 1 : -1 : 0]) b_last + i]];
    polyhedron(points = pts, faces = concat(side_faces, cap_in, cap_out), convexity = 6);
}

module spiral_bevel_gear_apex(z_cnt, rp, gamma, dir, twist_deg, hub_d, hub_h, bore_d, has_keyway, phase_deg) {
    z_h = -A0 * cos(gamma);
    r_ho = rp + addendum * cos(gamma);
    z_ho = z_h + addendum * sin(gamma);
    r_hr = rp - dedendum * cos(gamma);
    z_hr = z_h - dedendum * sin(gamma);
    r_to = s_toe * r_ho;
    z_to = s_toe * z_ho;
    r_tr = s_toe * r_hr;
    z_tr = s_toe * z_hr;
    z_base = z_hr - hub_h;

    difference() {
        union() {
            translate([0, 0, z_base])
                cylinder(d = hub_d, h = hub_h + 0.8, $fn = 96);
            rotate_extrude($fn = 96)
                polygon([
                    [0, z_hr - eps],
                    [r_hr, z_hr - eps],
                    [r_hr, z_hr],
                    [r_tr, z_tr],
                    [0, z_tr]
                ]);
            intersection() {
                rotate_extrude($fn = 96)
                    polygon([
                        [0, z_hr],
                        [r_hr, z_hr],
                        [r_ho, z_ho],
                        [r_to, z_to],
                        [r_tr, z_tr],
                        [0, z_tr]
                    ]);
                for (i = [0 : z_cnt - 1])
                    rotate([0, 0, phase_deg + i * 360 / z_cnt])
                        spiral_tooth_at_apex(rp, gamma, dir, twist_deg);
            }
        }
        translate([0, 0, z_base - eps])
            cylinder(d = bore_d, h = (z_tr - z_base) + 4, $fn = 72);
        if (has_keyway)
            translate([0, -key_w / 2, z_base - eps])
                cube([bore_d / 2 + key_depth, key_w, (z_tr - z_base) + 4]);
    }
}

// Assemble all 4 spiral bevel gears around shared 3D pitch-cone apex P = (0, 0, z_center)
translate([0, 0, z_center]) {
    // Body 1: Bottom Side Gear (CCW +16 deg spiral from heel to toe, hub base flat on z = 0)
    spiral_bevel_gear_apex(z_side, rp_s, gamma_s, +1, twist_side, side_hub_d, side_hub_h, side_bore_d, true, 0);
    // Body 2: Top Side Gear (rotated 180 deg about Y around P, teeth facing -Z)
    rotate([0, 180, 0])
        spiral_bevel_gear_apex(z_side, rp_s, gamma_s, +1, twist_side, side_hub_d, side_hub_h, side_bore_d, true, 0);
    // Body 3: Right Spider Pinion (opposite CW -24 deg spiral, half-tooth phase 15 deg)
    rotate([0, -90, 0])
        // Mutant: spider pinions given SAME +1 spiral hand as side gears -> spiral teeth cross and fuse
        spiral_bevel_gear_apex(z_pinion, rp_p, gamma_p, +1, twist_pinion, pinion_hub_d, pinion_hub_h, pinion_bore_d, false, 180 / z_pinion);
    // Body 4: Left Spider Pinion (opposite CW -24 deg spiral, half-tooth phase 15 deg)
    rotate([0, 90, 0])
        // Mutant: spider pinions given SAME +1 spiral hand as side gears -> spiral teeth cross and fuse
        spiral_bevel_gear_apex(z_pinion, rp_p, gamma_p, +1, twist_pinion, pinion_hub_d, pinion_hub_h, pinion_bore_d, false, 180 / z_pinion);
}
