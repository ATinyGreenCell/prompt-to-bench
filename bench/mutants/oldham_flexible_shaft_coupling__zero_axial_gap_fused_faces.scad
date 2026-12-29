// Mutant: zero axial clearance between flanges, tongues, and floating disc (all 3 bodies fuse at z = 14/20/26/32)
use <../reference/oldham_flexible_shaft_coupling.scad>

input_hub();
floating_central_disc(z0 = 14.0, z1 = 32.0, s1_z1 = 20.0, s2_z0 = 26.0);
output_hub();
