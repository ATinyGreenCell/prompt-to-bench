// 90-degree meshing spiral bevel gear pair (2-body, Z=16, m=2.5, 18 deg spiral)
// Category: hardware. Two strictly separate, non-touching, 3D-meshing 90-degree
// spiral conical miter bevel gears sharing the exact 3D pitch-cone apex
// P = (0, 0, 32.210 mm), with opposite spiral hands sweeping 18.0 degrees
// linearly in cone distance from heel (A0 = 28.284 mm) to toe (Ai = 18.284 mm):
//   - Body 1 (Vertical Gear A, Z axis, hub base flat on z = 0): Z = 16 teeth,
//     m = 2.5 mm, 45-deg pitch cone, 20-deg pressure angle, face width 10.0 mm,
//     0.70 mm tangential backlash and 0.40 mm radial tip clearance, tooth 0
//     centred on +X at heel, CCW (+18 deg) spiral from heel to toe, 26 x 10 mm
//     rear hub, 10.0 mm central bore with DIN 6885-A 3.0 x 1.4 mm keyway on +X.
//   - Body 2 (Horizontal Gear B, +X axis): rotated -90 deg about Y around P,
//     opposite CW (-18 deg) spiral hand in its local gear frame, phase-shifted
//     11.25 deg (half tooth) at heel, keyway facing +Z, meshing cleanly in 3D
//     with Gear A with zero contact anywhere (bodies = 2).
// Print: PETG or PLA, 0.16 mm layers, 4 perimeters (print gears flat on hubs).
// SPDX-License-Identifier: CERN-OHL-P-2.0

/* [Spiral bevel gear pair parameters] */
// number of teeth on each miter bevel gear
z_teeth = 16; // 1
// outer transverse module at heel (mm)
mod = 2.5; // 0.1
// pressure angle (degrees)
pressure_deg = 20.0; // 0.1
// face width measured along the 45-degree pitch cone (mm)
face_w = 10.0; // 0.1
// total helical spiral twist angle from heel (A0) to toe (Ai) (degrees)
spiral_twist_deg = 18.0; // 0.5
// total tangential backlash clearance at heel pitch circle (mm)
backlash = 0.70; // 0.05
// extra radial tip clearance on addendum (mm)
tip_clear = 0.40; // 0.05

/* [Rear hub and shaft bore] */
// rear cylindrical hub height behind heel root edge
hub_base_h = 10.0; // 0.1
// rear cylindrical hub outer diameter
hub_d = 26.0; // 0.1
// central shaft through-bore diameter
bore_d = 10.0; // 0.1
// DIN 6885-A radial keyway width
key_w = 3.0; // 0.1
// DIN 6885-A radial keyway depth past bore wall
key_depth = 1.4; // 0.1

/* [Hidden] */
eps = 0.2;
$fn = 96;

gamma = 45.0;
rp = mod * z_teeth / 2;                      // 20.0 mm
A0 = rp / sin(gamma);                        // 28.28427 mm
Ai = A0 - face_w;                            // 18.28427 mm
addendum = mod - tip_clear;                  // 2.10 mm
dedendum = 1.25 * mod;                       // 3.125 mm
z_heel = hub_base_h + dedendum * sin(gamma); // 12.2097 mm
z_apex = z_heel + rp / tan(gamma);           // 32.2097 mm
s_toe = Ai / A0;                             // 0.64645

// Spiral angle offset at cone scale s (0 at heel s=1, dir*spiral_twist_deg at toe s=s_toe)
function spiral_ang(s, dir) = dir * spiral_twist_deg * (1.0 - s) / (1.0 - s_toe);

function spiral_ring_pts(s, dir) =
    let(
        phi_s = spiral_ang(s, dir),
        us = [-dedendum - 0.6, -dedendum, -dedendum * 0.5, 0.0, addendum * 0.5, addendum],
        right = [
            for (u = us)
                let(
                    r_heel = rp + u * cos(gamma),
                    z_heel_u = z_heel + u * sin(gamma),
                    w_half = max(0.20, (PI * mod / 4) - backlash / 4 - u * tan(pressure_deg)),
                    ang = phi_s - (w_half / rp) * (180 / PI),
                    r = s * r_heel,
                    z = z_apex - s * (z_apex - z_heel_u)
                )
                [r * cos(ang), r * sin(ang), z]
        ],
        left = [
            for (i = [len(us) - 1 : -1 : 0])
                let(
                    u = us[i],
                    r_heel = rp + u * cos(gamma),
                    z_heel_u = z_heel + u * sin(gamma),
                    w_half = max(0.20, (PI * mod / 4) - backlash / 4 - u * tan(pressure_deg)),
                    ang = phi_s + (w_half / rp) * (180 / PI),
                    r = s * r_heel,
                    z = z_apex - s * (z_apex - z_heel_u)
                )
                [r * cos(ang), r * sin(ang), z]
        ]
    )
    concat(right, left);

// Variant: finer 16-station conical-helical loft, rotated 90 deg around Z and shifted off origin
module single_spiral_tooth(dir, n_stations = 16) {
    s_in = (Ai - 1.4) / A0;
    s_out = (A0 + 1.4) / A0;
    rings = [
        for (k = [0 : n_stations])
            spiral_ring_pts(s_in + (s_out - s_in) * k / n_stations, dir)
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

module bevel_envelope_2d() {
    r_ho = rp + addendum * cos(gamma);
    z_ho = z_heel + addendum * sin(gamma);
    r_hr = rp - dedendum * cos(gamma);
    z_hr = z_heel - dedendum * sin(gamma);
    r_to = s_toe * r_ho;
    z_to = z_apex - s_toe * (z_apex - z_ho);
    r_tr = s_toe * r_hr;
    z_tr = z_apex - s_toe * (z_apex - z_hr);
    polygon([
        [0, hub_base_h],
        [r_hr, hub_base_h],
        [r_ho, z_ho],
        [r_to, z_to],
        [r_tr, z_tr],
        [0, z_tr]
    ]);
}

module root_cone_body() {
    r_hr = rp - dedendum * cos(gamma);
    z_hr = z_heel - dedendum * sin(gamma);
    r_tr = s_toe * r_hr;
    z_tr = z_apex - s_toe * (z_apex - z_hr);
    rotate_extrude($fn = 120)
        polygon([
            [0, hub_base_h - eps],
            [r_hr, hub_base_h - eps],
            [r_hr, z_hr],
            [r_tr, z_tr],
            [0, z_tr]
        ]);
}

module spiral_bevel_gear(dir, phase_deg) {
    difference() {
        union() {
            cylinder(d = hub_d, h = hub_base_h + 1.0, $fn = 120);
            root_cone_body();
            intersection() {
                rotate_extrude($fn = 120)
                    bevel_envelope_2d();
                for (i = [0 : z_teeth - 1])
                    rotate([0, 0, phase_deg + i * 360 / z_teeth])
                        single_spiral_tooth(dir);
            }
        }
        translate([0, 0, -eps])
            cylinder(d = bore_d, h = z_apex + 5, $fn = 96);
        translate([0, -key_w / 2, -eps])
            cube([bore_d / 2 + key_depth, key_w, z_apex + 5]);
    }
}

translate([11.0, -7.5, 0]) rotate([0, 0, 90]) union() {
// Body 1: Vertical Gear A (dir = +1 CCW spiral from heel to toe, tooth 0 on +X at heel)
spiral_bevel_gear(+1, 0);

// Body 2: Horizontal Gear B (opposite spiral hand dir = -1 CW from heel to toe,
// rotated -90 deg about Y around shared apex P = (0, 0, z_apex), half-tooth phase = 11.25 deg)
translate([0, 0, z_apex])
    rotate([0, -90, 0])
        translate([0, 0, -z_apex])
            spiral_bevel_gear(-1, 180 / z_teeth);
}
