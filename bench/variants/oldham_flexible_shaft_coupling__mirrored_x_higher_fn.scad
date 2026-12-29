// Valid variant: mirrored across X (valid bed symmetry) with finer radial tessellation ($fn = 108)
use <../reference/oldham_flexible_shaft_coupling.scad>

$fn = 108;
mirror([1, 0, 0]) {
    input_hub();
    floating_central_disc();
    output_hub();
}
