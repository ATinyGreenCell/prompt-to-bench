// Stepped circular optical calibration target carrier
// Category: hardware. Bench-mounted passive holder for a removable target.
// Print: flat on the plate's underside, z=0; no support needed.
// Geometry reference only; not a physically validated fit.
// SPDX-License-Identifier: CERN-OHL-P-2.0

/* [Plate] */
// Length along X, mm
plate_x = 62;
// Width along Y, mm
plate_y = 38;
// Height along Z, mm
plate_z = 12;

/* [Openings] */
// Central through-hole diameter, mm
aperture_d = 18;
// Seating recess diameter, mm
seat_d = 26.4; // 0.1
// Height of the annular ledge above bed, mm
ledge_z = 8;
// Mounting through-hole diameter, mm
mount_d = 4.5; // 0.1
// Mounting hole offset from centre, mm
mount_x = 22;

/* [Hidden] */
$fn = 96;
eps = 0.02;
assert(ledge_z >= 0.8 && plate_z-ledge_z >= 0.8);
assert((seat_d-aperture_d)/2 >= 0.8);
assert(plate_y/2-seat_d/2 >= 0.8);
assert(mount_x-seat_d/2-mount_d/2 >= 0.8);
assert(plate_x/2-mount_x-mount_d/2 >= 0.8);

difference() {
    translate([-plate_x/2,-plate_y/2,0]) cube([plate_x,plate_y,plate_z]);
    translate([0,0,-eps]) cylinder(h=plate_z+2*eps,d=aperture_d);
    translate([0,0,ledge_z]) cylinder(h=plate_z-ledge_z+eps,d=seat_d);
    for(x=[-mount_x,mount_x])
        translate([x,0,-eps]) cylinder(h=plate_z+2*eps,d=mount_d);
}
