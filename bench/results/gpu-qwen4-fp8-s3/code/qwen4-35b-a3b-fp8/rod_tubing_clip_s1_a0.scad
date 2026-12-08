// Snap-on clip: tubing holder + lab stand rod mount
// Printed flat on XY plane, extruded in Z

$fn = 64;

// --- Dimensions (mm) ---

// Rod ring
rod_id = 12.7;          // Rod inner diameter
rod_wall = 3;           // Rod ring wall thickness
rod_od = rod_id + 2 * rod_wall;  // Rod ring outer diameter (18.7)
rod_opening = 10;       // Width of snap opening on -X side

// Tubing ring
tube_id = 6;            // Tubing inner diameter
tube_wall = 2;          // Tubing ring wall thickness
tube_od = tube_id + 2 * tube_wall;  // Tubing ring outer diameter (10)
tube_opening = 4.5;     // Width of snap opening on +X side
tube_cx = 15;           // Tubing ring centre X
tube_cy = 0;            // Tubing ring centre Y

// Bridge
bridge_x1 = 8;          // Bridge start X
bridge_x2 = 12;         // Bridge end X
bridge_width = 6;       // Bridge width in Y

// Extrusion
height = 10;            // Z height of the clip

// Epsilon for clean booleans
eps = 0.01;

// --- 2-D Profile ---

module profile_2d() {
    difference() {
        union() {
            // Rod ring (outer circle)
            circle(d = rod_od);

            // Tubing ring (outer circle)
            translate([tube_cx, tube_cy])
                circle(d = tube_od);

            // Bridge connecting the two rings
            translate([bridge_x1, -bridge_width / 2])
                square([bridge_x2 - bridge_x1, bridge_width]);
        }

        // Rod ring inner hole (through entire clip)
        circle(d = rod_id);

        // Rod ring snap opening on -X side
        // Remove everything with x < 0 and -5 < y < 5
        translate([-rod_od, -rod_opening / 2])
            square([rod_od + eps, rod_opening]);

        // Tubing ring inner hole
        translate([tube_cx, tube_cy])
            circle(d = tube_id);

        // Tubing ring snap opening on +X side
        // Remove everything with x > 15 and -2.25 < y < 2.25
        translate([tube_cx, -tube_opening / 2])
            square([tube_od, tube_opening]);
    }
}

// --- 3-D Part ---

linear_extrude(height = height)
    profile_2d();