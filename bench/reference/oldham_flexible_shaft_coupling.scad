// Oldham Flexible Shaft Coupling (3-Piece Assembled Parallel-Offset Sliding Pose)
// Body 1: Lower Input Hub at (0, 0) with transverse X-tongue, +Y keyway bore & +Y radial M4 set-screw boss (z = 0.0 .. 20.0 mm)
// Body 2: Floating Central Disc at (+2.0, 0) with orthogonal 90-deg lower X-slot, upper Y-slot & 14.0 mm relief bore (z = 14.6 .. 31.4 mm)
// Body 3: Upper Output Hub at (+2.0, +2.0) with transverse Y-tongue, +X keyway bore & +X radial M4 set-screw boss (z = 26.0 .. 46.0 mm)
// SPDX-License-Identifier: CERN-OHL-P-2.0

// --- Shared Coupling Envelope & Sliding-Fit Clearances ---
coupling_od = 48.0;         // Outer diameter of flanges and central floating disc (mm)
collar_d = 34.0;            // Clamping collar outer diameter on input & output hubs (mm)
collar_h = 10.0;            // Clamping collar height (mm)
flange_h = 4.0;             // Coupling flange thickness (mm)
tongue_h = 6.0;             // Transverse drive tongue height (mm)
tongue_w = 8.0;             // Transverse drive tongue width (mm)
slide_clear = 0.40;         // Sliding-fit clearance per flank between tongue and slot (mm)
slot_w = tongue_w + 2 * slide_clear; // Central disc orthogonal slot width = 8.8 mm
axial_gap = 0.60;           // Axial clearance between flange/disc and tongue-tip/slot-floor (mm)
disc_web_h = 4.8;           // Solid central web thickness between lower X-slot and upper Y-slot (mm)

// --- Parallel Misalignment Pose (Oldham Kinematics: X-slide = +2.0 mm, Y-slide = +2.0 mm) ---
offset_x = 2.0;             // Floating disc translation along input X-tongue (mm)
offset_y = 2.0;             // Output hub translation along central disc Y-slot (mm)

// --- Shaft Bores, DIN 6885-A Keyways & Radial M4 Set-Screw Bosses ---
shaft_bore_d = 12.0;        // Input and output shaft through-bore diameter (mm)
key_w = 4.0;                // DIN 6885-A keyway width (mm)
key_depth = 1.8;            // Radial keyway depth past 6.0 mm bore wall (to r = 7.8 mm)
disc_bore_d = 14.0;         // Central shaft-clearance relief bore through floating disc (mm)
boss_w = 12.0;              // Width of radial set-screw boss flat lug (mm)
boss_reach = 21.0;          // Radial distance from hub center to flat outer face of set-screw boss (mm)
setscrew_d = 4.2;           // Horizontal radial M4 set-screw bore diameter (mm)

// --- Derived Z Heights ---
z_flange1_0 = collar_h;                     // 10.0 mm
z_tongue1_0 = z_flange1_0 + flange_h;       // 14.0 mm
z_tongue1_1 = z_tongue1_0 + tongue_h;       // 20.0 mm
z_disc_0 = z_tongue1_0 + axial_gap;         // 14.6 mm
z_slot1_1 = z_tongue1_1 + axial_gap;        // 20.6 mm
z_slot2_0 = z_slot1_1 + disc_web_h;         // 25.4 mm
z_disc_1 = z_slot2_0 + tongue_h;            // 31.4 mm
z_tongue2_0 = z_slot2_0 + axial_gap;        // 26.0 mm
z_flange2_0 = z_disc_1 + axial_gap;         // 32.0 mm
z_collar2_0 = z_flange2_0 + flange_h;       // 36.0 mm
z_total = z_collar2_0 + collar_h;           // 46.0 mm

eps = 0.2;
$fn = 84;

module input_hub(tw = tongue_w, include_keyway = true, include_setscrew = true) {
    difference() {
        union() {
            // Lower clamping collar (z = 0.0 .. 10.0)
            cylinder(d = collar_d, h = collar_h + eps, $fn = 84);
            // Radial set-screw boss along +Y (z = 0.0 .. 10.0)
            translate([-boss_w / 2, 0, 0])
                cube([boss_w, boss_reach, collar_h + eps]);
            // Coupling flange (z = 10.0 .. 14.0)
            translate([0, 0, z_flange1_0])
                cylinder(d = coupling_od, h = flange_h, $fn = 96);
            // Transverse X-axis drive tongue clipped to coupling OD (z = 14.0 .. 20.0)
            translate([0, 0, z_tongue1_0 - eps])
                intersection() {
                    cylinder(d = coupling_od, h = tongue_h + eps, $fn = 96);
                    translate([-coupling_od, -tw / 2, -eps])
                        cube([2 * coupling_od, tw, tongue_h + 3 * eps]);
                }
        }
        // Concentric 12.0 mm shaft through-bore + DIN 6885-A 4.0 x 1.8 mm keyway along +Y
        translate([0, 0, -eps])
            linear_extrude(height = z_tongue1_1 + 2 * eps)
                union() {
                    circle(d = shaft_bore_d, $fn = 64);
                    if (include_keyway)
                        translate([-key_w / 2, 0])
                            square([key_w, shaft_bore_d / 2 + key_depth]);
                }
        // Horizontal radial M4 set-screw bore along +Y at z = 5.0 mm
        if (include_setscrew)
            translate([0, 0, collar_h / 2])
                rotate([-90, 0, 0])
                    cylinder(d = setscrew_d, h = boss_reach + 2 * eps, $fn = 48);
    }
}

module floating_central_disc(dx = offset_x, z0 = z_disc_0, z1 = z_disc_1,
                             s1_z1 = z_slot1_1, s2_z0 = z_slot2_0,
                             orthogonal_upper = true, include_relief_bore = true) {
    translate([dx, 0, 0])
        difference() {
            // Solid central disc body (z = 14.6 .. 31.4)
            translate([0, 0, z0])
                cylinder(d = coupling_od, h = z1 - z0, $fn = 96);
            // Lower transverse X-axis sliding slot (z = 14.6 .. 20.6, width 8.8 mm along Y)
            translate([-coupling_od, -slot_w / 2, z0 - eps])
                cube([2 * coupling_od, slot_w, (s1_z1 - z0) + eps]);
            // Upper orthogonal Y-axis sliding slot (z = 25.4 .. 31.4, width 8.8 mm along X)
            if (orthogonal_upper) {
                translate([-slot_w / 2, -coupling_od, s2_z0])
                    cube([slot_w, 2 * coupling_od, (z1 - s2_z0) + eps]);
            } else {
                translate([-coupling_od, -slot_w / 2, s2_z0])
                    cube([2 * coupling_od, slot_w, (z1 - s2_z0) + eps]);
            }
            // Central 14.0 mm shaft-clearance relief through-bore
            if (include_relief_bore)
                translate([0, 0, z0 - eps])
                    cylinder(d = disc_bore_d, h = (z1 - z0) + 2 * eps, $fn = 64);
        }
}

module output_hub(dx = offset_x, dy = offset_y, tw = tongue_w,
                  include_keyway = true, include_setscrew = true) {
    translate([dx, dy, 0])
        difference() {
            union() {
                // Transverse Y-axis drive tongue descending from flange (z = 26.0 .. 32.0)
                translate([0, 0, z_tongue2_0])
                    intersection() {
                        cylinder(d = coupling_od, h = tongue_h + eps, $fn = 96);
                        translate([-tw / 2, -coupling_od, -eps])
                            cube([tw, 2 * coupling_od, tongue_h + 3 * eps]);
                    }
                // Upper coupling flange (z = 32.0 .. 36.0)
                translate([0, 0, z_flange2_0])
                    cylinder(d = coupling_od, h = flange_h, $fn = 96);
                // Upper clamping collar (z = 36.0 .. 46.0)
                translate([0, 0, z_collar2_0 - eps])
                    cylinder(d = collar_d, h = collar_h + eps, $fn = 84);
                // Radial set-screw boss along +X (z = 36.0 .. 46.0)
                translate([0, -boss_w / 2, z_collar2_0 - eps])
                    cube([boss_reach, boss_w, collar_h + eps]);
            }
            // Concentric 12.0 mm shaft through-bore + DIN 6885-A 4.0 x 1.8 mm keyway along +X
            translate([0, 0, z_tongue2_0 - eps])
                linear_extrude(height = (z_total - z_tongue2_0) + 2 * eps)
                    union() {
                        circle(d = shaft_bore_d, $fn = 64);
                        if (include_keyway)
                            translate([0, -key_w / 2])
                                square([shaft_bore_d / 2 + key_depth, key_w]);
                    }
            // Horizontal radial M4 set-screw bore along +X at z = 41.0 mm
            if (include_setscrew)
                translate([0, 0, z_collar2_0 + collar_h / 2])
                    rotate([0, 90, 0])
                        cylinder(d = setscrew_d, h = boss_reach + 2 * eps, $fn = 48);
        }
}

// Assemble all 3 strictly separate bodies in parallel-offset working pose
input_hub();
floating_central_disc();
output_hub();
