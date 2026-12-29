// Dual-Phase Helical Cycloidal Reducer (5-Body 10:1 Assembled Drive)
// Body 1: Helical 11-pin monolithic stator housing (+18 deg CCW twist, z=0..22)
// Body 2: Lower helical 10-lobe cycloidal Disk A (+1..+8 deg CCW, O_A(z), z=5..12)
// Body 3: Upper 180-deg-opposed helical 10-lobe cycloidal Disk B (+9..+16 deg CCW, O_B(z)=-O_A(z), +18 deg half-lobe phase, z=13..20)
// Body 4: Dual-phase helical eccentric input cam shaft with 6.0 mm D-flat bore (z=0..27)
// Body 5: Monolithic 6-pin vertical output carrier flange threading both disks (z=5..25.5)

// --- Shared Kinematics ---
pin_count = 11;             // N = 11 helical stationary ring pins
pin_pitch_r = 36.0;         // R_p = 36.0 mm pin pitch radius
pin_d = 6.0;                // ring pin diameter (r_p = 3.0 mm)
ecc = 2.0;                  // eccentricity e = 2.0 mm
radial_clr = 0.45;          // radial clearance between lobes and pins
twist_rate = 1.0;           // +1.0 deg CCW per mm above z = 4.0 mm (+18 deg over 18 mm)

// --- Body 1: Helical 11-Pin Stator Housing ---
housing_od = 92.0;          // outer diameter
housing_id = 75.0;          // inner bore diameter (R_in = 37.5 mm)
floor_h = 4.0;              // bottom base plate thickness
housing_h = 22.0;           // total housing height
floor_bore_d = 16.0;        // central floor bore diameter
mount_bcd = 84.0;           // M4 mounting bolt circle diameter (R = 42.0 mm)
mount_hole_d = 4.4;         // M4 clearance hole diameter

// --- Bodies 2 & 3: Dual Helical Cycloidal Disks ---
disk_a_z0 = 5.0;            // Disk A bottom z
disk_a_h = 7.0;             // Disk A thickness (z = 5.0 to 12.0 mm)
disk_b_z0 = 13.0;           // Disk B bottom z (1.0 mm axial gap above Disk A)
disk_b_h = 7.0;             // Disk B thickness (z = 13.0 to 20.0 mm)
disk_bore_d = 22.0;         // eccentric bearing bore diameter
out_hole_r = 20.0;          // pitch radius of 6 output pins/holes
out_hole_d = 10.0;          // output clearance hole diameter in each disk
out_hole_n = 6;             // 6 output pins at 0, 60, ..., 300 deg
curve_steps = 480;          // smooth epitrochoid polygon sampling
twist_slices = 20;          // vertical twist slices per disk

// --- Body 4: Dual-Phase Helical Eccentric Input Cam Shaft ---
shaft_d = 15.0;             // concentric journal / spacer / stub diameter
shaft_h = 27.0;             // total shaft height (z = 0 to 27.0 mm)
cam_d = 21.0;               // eccentric cam lobe diameter (0.5 mm radial clearance to 22 mm bore)
in_bore_d = 6.0;            // central D-flat input bore diameter
d_flat_x = 2.5;             // flat vertical chord on +X side (5.5 mm across flat)

// --- Body 5: Monolithic 6-Pin Output Carrier Flange ---
carrier_z0 = 21.5;          // output flange bottom z (1.5 mm axial clearance above Disk B)
carrier_h = 4.0;            // output flange thickness (z = 21.5 to 25.5 mm)
carrier_od = 52.0;          // output flange outer diameter
carrier_id = 16.0;          // central shaft clearance bore (0.5 mm radial clearance to 15 mm shaft)
out_pin_d = 5.0;            // output carrier pin diameter (0.5 mm clearance inside 10 mm holes)
out_pin_z0 = 5.0;           // output pins descend cleanly through both Disk B and Disk A

eps = 0.2;
$fn = 72;

r_eff = pin_d / 2 + radial_clr; // 3.45 mm

function cyclo_psi(t) =
    atan2(sin((1 - pin_count) * t), (pin_pitch_r / (ecc * pin_count)) - cos((1 - pin_count) * t));

function cyclo_pt(t) = [
    pin_pitch_r * cos(t) - r_eff * cos(t + cyclo_psi(t)) - ecc * cos(pin_count * t),
    -pin_pitch_r * sin(t) + r_eff * sin(t + cyclo_psi(t)) + ecc * sin(pin_count * t)
];

// Watertight lofted helical-orbit cylinder whose center follows (px + s*ecc*cos(phi(z)), py + s*ecc*sin(phi(z)))
module helical_orbit_cylinder(px, py, sign_e, d_cyl, z0, h_cyl, n_steps = 16, n_t = 64) {
    r = d_cyl / 2;
    n_rings = n_steps + 1;
    ring_verts = [
        for (s = [0 : n_steps])
            let (
                z = z0 + (s / n_steps) * h_cyl,
                ph = twist_rate * (z - floor_h),
                cx = px + sign_e * ecc * cos(ph),
                cy = py + sign_e * ecc * sin(ph)
            )
            for (k = [0 : n_t - 1])
                let (th = k * 360 / n_t)
                [cx + r * cos(th), cy + r * sin(th), z]
    ];
    p0 = twist_rate * (z0 - floor_h);
    p1 = twist_rate * (z0 + h_cyl - floor_h);
    bot_c = [px + sign_e * ecc * cos(p0), py + sign_e * ecc * sin(p0), z0];
    top_c = [px + sign_e * ecc * cos(p1), py + sign_e * ecc * sin(p1), z0 + h_cyl];
    ib = n_rings * n_t;
    it = ib + 1;
    side_faces = [
        for (s = [0 : n_steps - 1])
            for (k = [0 : n_t - 1])
                let (kn = (k + 1) % n_t)
                [s * n_t + k, (s + 1) * n_t + k, (s + 1) * n_t + kn, s * n_t + kn]
    ];
    bot_faces = [
        for (k = [0 : n_t - 1])
            let (kn = (k + 1) % n_t)
            [ib, k, kn]
    ];
    top_faces = [
        for (k = [0 : n_t - 1])
            let (kn = (k + 1) % n_t)
            [it, n_steps * n_t + kn, n_steps * n_t + k]
    ];
    polyhedron(
        points = concat(ring_verts, [bot_c, top_c]),
        faces = concat(side_faces, bot_faces, top_faces),
        convexity = 4
    );
}

module helical_pin_housing() {
    pin_h = housing_h - floor_h; // 18.0 mm -> +18.0 deg CCW twist
    difference() {
        union() {
            cylinder(d = housing_od, h = floor_h);
            translate([0, 0, floor_h - eps])
                difference() {
                    cylinder(d = housing_od, h = pin_h + eps);
                    translate([0, 0, -eps])
                        cylinder(d = housing_id, h = pin_h + 3 * eps);
                }
            // 11 integral helical ring pins twisting +18 deg CCW from z=4 to z=22
            // OpenSCAD linear_extrude twist is CW for positive values -> use negative twist for CCW!
            translate([0, 0, floor_h - eps])
                rotate([0, 0, -twist_rate * eps])
                    linear_extrude(height = pin_h + eps, twist = -twist_rate * (pin_h + eps), slices = 36, convexity = 10)
                        for (k = [0 : pin_count - 1]) {
                            ang = k * 360 / pin_count;
                            translate([pin_pitch_r * cos(ang), pin_pitch_r * sin(ang)])
                                circle(d = pin_d, $fn = 48);
                        }
        }
        translate([0, 0, -eps])
            cylinder(d = floor_bore_d, h = floor_h + 2 * eps);
        for (i = [0 : 3]) {
            ang = 45 + i * 90;
            translate([(mount_bcd / 2) * cos(ang), (mount_bcd / 2) * sin(ang), -eps])
                cylinder(d = mount_hole_d, h = housing_h + 2 * eps);
        }
    }
}

module helical_cycloidal_disk(z0, h_disk, sign_e, phase_deg) {
    pts = [for (i = [0 : curve_steps - 1]) cyclo_pt(i * 360 / curve_steps)];
    phi0 = twist_rate * (z0 - floor_h);
    dphi = twist_rate * h_disk;
    difference() {
        // Outer epitrochoid disk + eccentric bore rotated by phi(z) around (0, 0)
        translate([0, 0, z0])
            rotate([0, 0, phi0])
                linear_extrude(height = h_disk, twist = -dphi, slices = twist_slices, convexity = 10)
                    translate([sign_e * ecc, 0])
                        difference() {
                            rotate([0, 0, phase_deg])
                                polygon(points = pts);
                            circle(d = disk_bore_d);
                        }
        // 6 output roller holes tracking P_j + sign_e * O(z) so vertical output pins have 0.50 mm clearance everywhere
        for (j = [0 : out_hole_n - 1]) {
            ang = j * 360 / out_hole_n;
            helical_orbit_cylinder(
                out_hole_r * cos(ang), out_hole_r * sin(ang),
                sign_e, out_hole_d,
                z0 - eps, h_disk + 2 * eps, n_steps = 8
            );
        }
    }
}

module dual_eccentric_input_shaft() {
    difference() {
        union() {
            // Lower concentric journal (z = 0 to 5.0)
            cylinder(d = shaft_d, h = disk_a_z0 + eps);
            // Lower helical eccentric cam A (z = 5.0 to 12.0)
            helical_orbit_cylinder(0, 0, +1, cam_d, disk_a_z0, disk_a_h, n_steps = 12);
            // Middle concentric spacer (z = 12.0 to 13.0)
            translate([0, 0, disk_a_z0 + disk_a_h - eps])
                cylinder(d = shaft_d, h = (disk_b_z0 - (disk_a_z0 + disk_a_h)) + 2 * eps);
            // Upper 180-deg-opposed helical eccentric cam B (z = 13.0 to 20.0)
            helical_orbit_cylinder(0, 0, -1, cam_d, disk_b_z0, disk_b_h, n_steps = 12);
            // Upper concentric shaft (z = 20.0 to 27.0)
            translate([0, 0, disk_b_z0 + disk_b_h - eps])
                cylinder(d = shaft_d, h = shaft_h - (disk_b_z0 + disk_b_h) + eps);
        }
        // Central 6.0 mm D-flat through-bore (flat at x = +2.5 mm)
        translate([0, 0, -eps])
            linear_extrude(height = shaft_h + 2 * eps)
                difference() {
                    circle(d = in_bore_d);
                    translate([d_flat_x, -in_bore_d])
                        square([in_bore_d, 2 * in_bore_d]);
                }
    }
}

module output_pin_carrier() {
    difference() {
        union() {
            translate([0, 0, carrier_z0])
                cylinder(d = carrier_od, h = carrier_h);
            for (j = [0 : out_hole_n - 1]) {
                ang = j * 360 / out_hole_n;
                translate([out_hole_r * cos(ang), out_hole_r * sin(ang), out_pin_z0])
                    cylinder(d = out_pin_d, h = carrier_z0 - out_pin_z0 + eps, $fn = 48);
            }
        }
        translate([0, 0, carrier_z0 - eps])
            cylinder(d = carrier_id, h = carrier_h + 2 * eps);
    }
}

// Assemble all 5 strictly separate bodies
rotate([0, 0, 90]) {
    helical_pin_housing();
    helical_cycloidal_disk(disk_a_z0, disk_a_h, +1, 0.0);
    helical_cycloidal_disk(disk_b_z0, disk_b_h, -1, 18.0);
    dual_eccentric_input_shaft();
    output_pin_carrier();
}
