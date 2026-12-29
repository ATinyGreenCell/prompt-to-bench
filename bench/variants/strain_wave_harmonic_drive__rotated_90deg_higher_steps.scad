// Strain-Wave (Harmonic) Gear Reducer (4-Body 20:1 Assembled Elliptical Meshing Pose)
// Body 1: 42-tooth internal Circular Spline stator housing (z = 0.0 .. 23.0 mm)
// Body 2: Elliptically deformed 40-tooth Flexspline cup with circular-to-elliptical lofted skirt (z = 5.0 .. 22.0 mm)
// Body 3: Elliptical Wave Generator input cam with 6.0 mm D-flat bore and 2 tooling holes (z = 11.5 .. 28.0 mm)
// Body 4: Coaxial keyed output pilot hub with 8.0 mm bore + 3.0 x 1.4 mm +Y keyway (z = 0.0 .. 9.5 mm)

// --- Shared Harmonic Kinematics (20:1 reduction: Z_c = 42, Z_f = 40) ---
zc = 42;                    // Circular Spline internal tooth count
zf = 40;                    // Flexspline external tooth count
rc0 = 33.0;                 // Circular Spline pitch radius (mm)
rf0 = 30.70;                // Flexspline neutral pitch radius (mm)
wave_amp = 1.60;            // Radial elliptical wave deflection delta (mm), major axis along +-X
tooth_amp = 0.90;           // Sinusoidal S-tooth half-height A (mm)
curve_steps = 600;          // Smooth polar sampling around toothed rings

// --- Body 1: Circular Spline Stator Housing ---
housing_od = 86.0;          // Outer stator diameter (mm)
floor_h = 4.0;              // Bottom base plate thickness (z = 0.0 .. 4.0 mm)
cavity_z1 = 11.0;           // Top of smooth lower stator cavity (z = 4.0 .. 11.0 mm)
housing_h = 23.0;           // Total stator housing height (z = 0.0 .. 23.0 mm)
floor_bore_d = 24.0;        // Central floor clearance bore for output hub (mm)
cavity_id = 72.0;           // Smooth lower cavity inner diameter (R = 36.0 mm)
mount_bcd = 78.0;           // M4 mounting bolt circle diameter (R = 39.0 mm)
mount_hole_d = 4.4;         // M4 clearance through-hole diameter (mm)

// --- Body 2: Elliptically Deformed Flexspline Cup ---
flex_z0 = 5.0;              // Flexspline bottom z (1.0 mm axial clearance above floor z = 4.0)
diaphragm_h = 3.0;          // Circular output diaphragm thickness (z = 5.0 .. 8.0 mm)
diaphragm_od = 58.0;        // Circular output diaphragm outer diameter (R = 29.0 mm)
diaphragm_id = 16.0;        // Central pilot clearance bore (R = 8.0 mm)
out_bolt_bcd = 44.0;        // 6x M3 output mounting bolt circle diameter (R = 22.0 mm)
out_bolt_d = 3.4;           // M3 clearance through-hole diameter (mm)
out_bolt_n = 6;             // 6 output holes at 0, 60, ..., 300 deg
skirt_z0 = 8.0;             // Bottom of circular-to-elliptical lofted skirt
rim_z0 = 11.5;              // Bottom of 40-tooth elliptical flexspline rim (skirt height 3.5 mm)
flex_z1 = 22.0;             // Top of flexspline rim (total flexspline height 17.0 mm)
flex_inner_r0 = 26.80;      // Neutral inner raceway radius (elliptical bore: 26.80 + 1.60*cos(2*th))
loft_steps = 12;            // Vertical loft slices for skirt transition
skirt_n = 144;              // Angular segments for lofted elliptical surfaces

// --- Body 3: Elliptical Wave Generator Input Cam ---
wg_z0 = 11.5;               // Wave generator bottom z (3.5 mm above flexspline floor)
wg_cam_z1 = 22.0;           // Top of elliptical cam body (height 10.5 mm)
wg_z1 = 28.0;               // Top of concentric input shaft hub (total height 16.5 mm)
wg_r0 = 26.20;              // Neutral cam radius (0.60 mm uniform radial clearance inside flexspline)
wg_hub_d = 18.0;            // Concentric upper input shaft hub diameter (mm)
wg_tool_r = 18.0;           // Radial offset of two major-axis tooling holes at (+-18, 0)
wg_tool_d = 6.0;            // Tooling through-hole diameter (mm)
in_bore_d = 6.0;            // Central D-flat input through-bore diameter (mm)
d_flat_x = 2.5;             // Flat vertical chord on +X side (5.5 mm across flat)

// --- Body 4: Coaxial Keyed Output Pilot Hub ---
pilot_collar_h = 4.0;       // Lower collar height inside stator floor bore (z = 0.0 .. 4.0 mm)
pilot_collar_d = 22.0;      // Lower collar outer diameter (1.0 mm clearance in 24.0 mm floor bore)
pilot_z1 = 9.5;             // Top of upper pilot spigot (2.0 mm clearance below wave generator)
pilot_spigot_d = 14.8;      // Upper pilot spigot diameter (0.60 mm clearance in 16.0 mm bore)
out_bore_d = 8.0;           // Central output shaft through-bore diameter (mm)
keyway_w = 3.0;             // Rectangular output keyway width along X (mm)
keyway_depth = 1.4;         // Radial keyway depth past 4.0 mm bore wall along +Y (to y = 5.4 mm)

eps = 0.2;
$fn = 96;

// Polar contour generators
function circular_spline_pts(n = curve_steps) = [
    for (i = [0 : n - 1])
        let (th = i * 360 / n, r = rc0 + tooth_amp * cos(zc * th))
        [r * cos(th), r * sin(th)]
];

function flexspline_outer_pts(n = curve_steps, amp = wave_amp, z_teeth = zf, phase_deg = 0) = [
    for (i = [0 : n - 1])
        let (th = i * 360 / n, r = rf0 + amp * cos(2 * th) + tooth_amp * cos(z_teeth * th + phase_deg))
        [r * cos(th), r * sin(th)]
];

function elliptical_pts(r0, amp, n = skirt_n, rot_deg = 0) = [
    for (i = [0 : n - 1])
        let (th = i * 360 / n, r = r0 + amp * cos(2 * (th - rot_deg)))
        [r * cos(th), r * sin(th)]
];

// Watertight lofted solid whose cross-section morphs from radius r0 at z_lo to r0 + amp*cos(2*th)
// at z_ramp_top, then continues straight up to z_hi.
module lofted_elliptical_solid(r0, amp, z_lo, z_ramp_top, z_hi, n_ramp = loft_steps, n_t = skirt_n) {
    z_list = concat(
        [for (s = [0 : n_ramp]) z_lo + (s / n_ramp) * (z_ramp_top - z_lo)],
        z_hi > z_ramp_top ? [z_hi] : []
    );
    n_rings = len(z_list);
    ring_verts = [
        for (ri = [0 : n_rings - 1])
            let (
                z = z_list[ri],
                u = z_ramp_top > z_lo ? min(1, max(0, (z - z_lo) / (z_ramp_top - z_lo))) : 1
            )
            for (k = [0 : n_t - 1])
                let (th = k * 360 / n_t, r = r0 + (u * amp) * cos(2 * th))
                [r * cos(th), r * sin(th), z]
    ];
    ib = n_rings * n_t;
    it = ib + 1;
    side_faces = [
        for (ri = [0 : n_rings - 2])
            for (k = [0 : n_t - 1])
                let (kn = (k + 1) % n_t)
                [ri * n_t + k, (ri + 1) * n_t + k, (ri + 1) * n_t + kn, ri * n_t + kn]
    ];
    bot_faces = [
        for (k = [0 : n_t - 1])
            let (kn = (k + 1) % n_t)
            [ib, k, kn]
    ];
    top_faces = [
        for (k = [0 : n_t - 1])
            let (kn = (k + 1) % n_t)
            [it, (n_rings - 1) * n_t + kn, (n_rings - 1) * n_t + k]
    ];
    polyhedron(
        points = concat(ring_verts, [[0, 0, z_lo], [0, 0, z_hi]]),
        faces = concat(side_faces, bot_faces, top_faces),
        convexity = 4
    );
}

module circular_spline_housing() {
    difference() {
        cylinder(d = housing_od, h = housing_h);
        // Central floor bore (z = 0 .. 4.0)
        translate([0, 0, -eps])
            cylinder(d = floor_bore_d, h = floor_h + 2 * eps);
        // Lower smooth cavity bore (z = 4.0 .. 11.0)
        translate([0, 0, floor_h])
            cylinder(d = cavity_id, h = (cavity_z1 - floor_h) + eps);
        // Upper 42-tooth internal Circular Spline cutout (z = 11.0 .. 23.0)
        translate([0, 0, cavity_z1 - eps])
            linear_extrude(height = (housing_h - cavity_z1) + 2 * eps, convexity = 10)
                polygon(points = circular_spline_pts());
        // Four M4 mounting through-holes on 78.0 mm BCD at 45, 135, 225, 315 deg
        for (i = [0 : 3]) {
            ang = 45 + i * 90;
            translate([(mount_bcd / 2) * cos(ang), (mount_bcd / 2) * sin(ang), -eps])
                cylinder(d = mount_hole_d, h = housing_h + 2 * eps, $fn = 48);
        }
    }
}

module flexspline_cup(amp = wave_amp, z_teeth = zf, phase_deg = 0) {
    difference() {
        union() {
            // Circular output diaphragm (z = 5.0 .. 8.0)
            translate([0, 0, flex_z0])
                cylinder(d = diaphragm_od, h = diaphragm_h + eps);
            // Smooth circular-to-elliptical lofted outer skirt (z = 8.0 .. 11.5)
            lofted_elliptical_solid(diaphragm_od / 2, amp, skirt_z0, rim_z0, rim_z0 + eps);
            // Upper elliptically deformed 40-tooth external flexspline rim (z = 11.5 .. 22.0)
            translate([0, 0, rim_z0])
                linear_extrude(height = flex_z1 - rim_z0, convexity = 10)
                    polygon(points = flexspline_outer_pts(curve_steps, amp, z_teeth, phase_deg));
        }
        // Continuous lofted inner cavity (circular at z = 8.0, elliptical from z = 11.5 .. 22.0)
        lofted_elliptical_solid(flex_inner_r0, amp, skirt_z0, rim_z0, flex_z1 + eps);
        // Central 16.0 mm pilot bore through bottom diaphragm
        translate([0, 0, flex_z0 - eps])
            cylinder(d = diaphragm_id, h = diaphragm_h + 2 * eps);
        // Six 3.4 mm M3 output mounting through-holes on 44.0 mm BCD
        for (j = [0 : out_bolt_n - 1]) {
            ang = j * 360 / out_bolt_n;
            translate([(out_bolt_bcd / 2) * cos(ang), (out_bolt_bcd / 2) * sin(ang), flex_z0 - eps])
                cylinder(d = out_bolt_d, h = diaphragm_h + 2 * eps, $fn = 40);
        }
    }
}

module wave_generator_cam(rot_deg = 0, include_d_flat = true) {
    difference() {
        union() {
            // Lower elliptical wave generator cam body (z = 11.5 .. 22.0)
            translate([0, 0, wg_z0])
                linear_extrude(height = wg_cam_z1 - wg_z0, convexity = 6)
                    polygon(points = elliptical_pts(wg_r0, wave_amp, skirt_n, rot_deg));
            // Integral concentric upper input shaft hub (z = 22.0 .. 28.0)
            translate([0, 0, wg_cam_z1 - eps])
                cylinder(d = wg_hub_d, h = (wg_z1 - wg_cam_z1) + eps);
        }
        // Two 6.0 mm balance/tooling through-holes along major axis at (+-18, 0)
        for (s = [-1, 1]) {
            translate([s * wg_tool_r * cos(rot_deg), s * wg_tool_r * sin(rot_deg), wg_z0 - eps])
                cylinder(d = wg_tool_d, h = (wg_cam_z1 - wg_z0) + 2 * eps, $fn = 48);
        }
        // Central 6.0 mm D-flat input through-bore (flat at x = +2.5 mm)
        translate([0, 0, wg_z0 - eps])
            linear_extrude(height = (wg_z1 - wg_z0) + 2 * eps)
                difference() {
                    circle(d = in_bore_d);
                    if (include_d_flat)
                        translate([d_flat_x, -in_bore_d])
                            square([in_bore_d, 2 * in_bore_d]);
                }
    }
}

module output_pilot_hub(keyway_rot_deg = 90) {
    difference() {
        union() {
            // Lower concentric collar inside stator floor bore (z = 0.0 .. 4.0)
            cylinder(d = pilot_collar_d, h = pilot_collar_h + eps);
            // Upper concentric pilot spigot inside flexspline central bore (z = 4.0 .. 9.5)
            translate([0, 0, pilot_collar_h])
                cylinder(d = pilot_spigot_d, h = pilot_z1 - pilot_collar_h);
        }
        // Concentric 8.0 mm output bore with 3.0 x 1.4 mm rectangular keyway along +Y (rot = 90 deg)
        translate([0, 0, -eps])
            linear_extrude(height = pilot_z1 + 2 * eps)
                union() {
                    circle(d = out_bore_d);
                    rotate([0, 0, keyway_rot_deg])
                        translate([0, -keyway_w / 2])
                            square([out_bore_d / 2 + keyway_depth, keyway_w]);
                }
    }
}

// Assemble all 4 strictly separate bodies
rotate([0, 0, 90]) {
    circular_spline_housing();
    flexspline_cup();
    wave_generator_cam();
    output_pilot_hub();
}
