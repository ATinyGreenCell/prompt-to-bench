// Snap-on clip: tubing holder + lab stand rod mount
// Printed flat on XY plane, extruded 10 mm in Z

$fn = 64;

// --- Named dimensions ---
height = 10;              // extrusion height (Z)

// Rod ring
rod_id = 12.7;            // rod inner diameter (1/2 inch)
rod_wall = 3;             // rod ring wall thickness
rod_od = rod_id + 2 * rod_wall;  // rod outer diameter = 18.7
rod_opening_w = 10;       // snap opening width on -X side

// Tubing ring
tube_id = 6;              // tubing inner diameter
tube_wall = 2;            // tubing ring wall thickness
tube_od = tube_id + 2 * tube_wall;  // tubing outer diameter = 10
tube_opening_w = 4.5;     // opening width on +X side
tube_cx = 15;             // tubing ring centre X
tube_cy = 0;              // tubing ring centre Y

// Bridge
bridge_x1 = 8;            // bridge start X
bridge_x2 = 12;           // bridge end X
bridge_w = 6;             // bridge width (Y)

// --- 2-D profile ---
module profile_2d() {
    difference() {
        union() {
            // Rod ring (outer circle)
            circle(d = rod_od);
            // Tubing ring (outer circle)
            translate([tube_cx, tube_cy]) circle(d = tube_od);
            // Bridge connecting the two rings
            translate([bridge_x1, -bridge_w / 2])
                square([bridge_x2 - bridge_x1, bridge_w]);
        }

        // Rod ring inner hole
        circle(d = rod_id);

        // Tubing ring inner hole
        translate([tube_cx, tube_cy]) circle(d = tube_id);

        // Rod snap opening: remove everything with x < 0 and -5 < y < 5
        translate([-rod_od, -rod_opening_w / 2])
            square([rod_od, rod_opening_w]);

        // Tubing opening: remove everything with x > 15 and -2.25 < y < 2.25
        translate([tube_cx, -tube_opening_w / 2])
            square([tube_od, tube_opening_w]);
    }
}

// --- 3-D solid ---
linear_extrude(height = height)
    profile_2d();