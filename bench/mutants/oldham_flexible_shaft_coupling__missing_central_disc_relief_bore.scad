// Mutant: solid floating central disc web missing the central 14.0 mm shaft-clearance relief through-bore
use <../reference/oldham_flexible_shaft_coupling.scad>

input_hub();
floating_central_disc(include_relief_bore = false);
output_hub();
