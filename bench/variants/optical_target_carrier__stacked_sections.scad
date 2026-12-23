// Equivalent construction by stacking separately extruded sections.
// SPDX-License-Identifier: CERN-OHL-P-2.0
$fn=96;
module section(d) {
    difference() {
        square([62,38],center=true);
        circle(d=d);
        for(x=[-24,24]) translate([x,0]) circle(d=4.5);
    }
}
union() {
    linear_extrude(8) section(18);
    translate([0,0,8]) linear_extrude(4) section(26.4);
}
