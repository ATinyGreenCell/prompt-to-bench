// Mutant: floating central disc has parallel X-axis upper slot instead of orthogonal 90-deg Y-axis slot (collides/fuses with upper output hub Y-tongue)
use <../reference/oldham_flexible_shaft_coupling.scad>

input_hub();
floating_central_disc(orthogonal_upper = false);
output_hub();
