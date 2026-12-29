// Valid variant: rotated 90 deg CCW around Z and shifted off-origin in XY (valid rigid bed transform)
use <../reference/oldham_flexible_shaft_coupling.scad>

translate([15.0, -11.0, 0])
    rotate([0, 0, 90]) {
        input_hub();
        floating_central_disc();
        output_hub();
    }
