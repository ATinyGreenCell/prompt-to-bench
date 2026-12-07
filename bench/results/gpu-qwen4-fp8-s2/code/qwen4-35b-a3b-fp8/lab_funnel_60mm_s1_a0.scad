// Lab Funnel – upright, wide opening at top
// All dimensions in mm

$fn = 64;

// --- Dimensions ---
spout_od       = 10;    // Spout outer diameter
spout_h        = 20;    // Spout height (z = 0 to z = 20)
cone_od        = 60;    // Cone outer diameter at rim
cone_h         = 30;    // Cone height (z = 20 to z = 50)
wall           = 1.6;   // Wall thickness everywhere
spout_id       = spout_od - 2 * wall;   // Spout bore = 6.8 mm
cone_id        = cone_od - 2 * wall;    // Cone inner diameter at rim = 56.8 mm
total_h        = spout_h + cone_h;      // Total height = 50 mm
eps            = 0.01;  // Small epsilon to avoid coplanar faces

// --- Derived ---
// Cone inner radius at the junction (z = 20) for uniform wall thickness.
// The outer cone radius goes from spout_od/2 at z=20 to cone_od/2 at z=50.
// The inner cone must be offset inward by wall measured perpendicular to the
// outer surface.  For a cone with half-angle alpha, the radial offset equals
// wall / cos(alpha).
//
// tan(alpha) = (cone_od/2 - spout_od/2) / cone_h
// We compute the inner cone radii so the wall is 1.6 mm everywhere.

tan_alpha = (cone_od / 2 - spout_od / 2) / cone_h;
cos_alpha = 1 / sqrt(1 + tan_alpha * tan_alpha);
radial_offset = wall / cos_alpha;

cone_ir_bottom = spout_od / 2 - radial_offset;   // Inner radius at z = 20
cone_ir_top    = cone_od / 2 - radial_offset;     // Inner radius at z = 50

// --- Build the solid ---
module funnel() {
    difference() {
        // Outer shape: spout cylinder + cone
        union() {
            // Spout outer cylinder
            cylinder(h = spout_h, d = spout_od);
            // Cone outer surface
            translate([0, 0, spout_h])
                cylinder(h = cone_h, d1 = spout_od, d2 = cone_od);
        }

        // Inner bore (cut through everything)
        union() {
            // Spout bore – extends below z=0 and up into cone region
            translate([0, 0, -eps])
                cylinder(h = spout_h + eps, d = spout_id);

            // Cone inner bore – from z = spout_h to z = total_h + eps
            translate([0, 0, spout_h])
                cylinder(h = cone_h + eps,
                         r1 = cone_ir_bottom,
                         r2 = cone_ir_top + tan_alpha * eps);
        }
    }
}

funnel();