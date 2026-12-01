$fn = 64; LED_R = 15;
style = 0;
include <knobdefs.scad>
names = ["1 BAKELITE", "2 HI-FI", "3 DIMPLE", "4 RECORD"];
cols = ["#3b2416", "#b9b9b4", "#d9d2c3", "#6a6a6a"];
color("#1c1d20") translate([-25, -28, -3]) cube([200, 56, 3]);
for (s = [1:4]) translate([(s - 1) * 50, 0, 0]) {
    for (a = [0:30:330]) color(a <= 210 ? "#ffb347" : "#444") translate([LED_R * sin(a), LED_R * cos(a), -0.4]) cylinder(d = 2.4, h = 0.5);
    color(cols[s - 1]) translate([0, 0, 0.2]) rotate(-30) let($style = s) knob();
    color("#ddd") translate([0, -24, 0]) linear_extrude(0.3) text(names[s - 1], size = 3.2, halign = "center", font = "Inter:style=Bold");
}
