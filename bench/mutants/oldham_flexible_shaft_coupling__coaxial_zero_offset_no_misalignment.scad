// Mutant: coaxial zero-offset assembly (dx = 0, dy = 0) instead of assembled (+2.0, +2.0) parallel-offset working pose
use <../reference/oldham_flexible_shaft_coupling.scad>

input_hub();
floating_central_disc(dx = 0.0);
output_hub(dx = 0.0, dy = 0.0);
