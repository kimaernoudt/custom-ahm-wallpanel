// Knob style study (design only). openscad -D style=1 -o k1.png knobs.scad
use <../ahm-panel.scad>
style = 1;   // 1 fluted bakelite | 2 stepped hi-fi | 3 dimple disc | 4 pointer bar
$fn = 96;
H = 90; T = 3; KX = [25, 65, 105, 145]; KY = 30; LED_R = 15;
function fy(y) = H - y;
GAP = 0.2;   // skirt hovers 0.2 mm over the faceplate: a push stops there, before the switch (0.5 mm) clicks

module knob() {
    if (style == 1) {   // fluted bakelite, 22 mm, 9 mm tall, white line
        difference() {
            union() {
                cylinder(d = 22, h = 2);
                translate([0, 0, 2]) difference() {
                    cylinder(d1 = 20, d2 = 17, h = 7);
                    for (a = [0:20:340]) rotate(a) translate([10.6, 0, -1]) cylinder(d = 2.6, h = 9);
                }
            }
            translate([0, 4, 8.6]) cube([1.2, 9, 1], center = true);
        }
    } else if (style == 2) {   // stepped hi-fi: wide low skirt + knurled cap
        difference() {
            union() {
                cylinder(d1 = 24, d2 = 23, h = 2.2);
                translate([0, 0, 2.2]) difference() {
                    cylinder(d = 15, h = 5.5);
                    for (a = [0:10:350]) rotate(a) translate([7.6, 0, 0.6]) cylinder(d = 0.9, h = 6, $fn = 6);
                }
            }
            translate([0, 9.5, 2]) cylinder(d = 1.6, h = 1);   // dot on the skirt
        }
    } else if (style == 3) {   // flat disc with finger dimple, 6 mm tall
        difference() {
            cylinder(d = 22, h = 6);
            translate([0, 5, 6 + 12 - 0.9]) sphere(r = 12);
            translate([0, 0, 5.9]) rotate_extrude() translate([11, 0]) circle(0.6);
        }
    } else {   // pointer bar on a low disc
        cylinder(d1 = 22, d2 = 21, h = 2.5);
        hull() {
            translate([0, -8.5, 2.5]) cylinder(d = 5, h = 5);
            translate([0, 8.5, 2.5]) cylinder(d = 3, h = 5);
        }
    }
}
module knob_col() {   // style 2/1 two tone
    if (style == 1) color("#3b2416") knob();
    else if (style == 2) color("#b9b9b4") knob();
    else if (style == 3) color("#d9d2c3") knob();
    else color("#262626") knob();
}

color("#1c1d20") faceplate();
color("#e8e8e8") labels();
for (i = [0:3]) {
    translate([KX[i], fy(KY), T + GAP]) rotate(-40 + i * 35) knob_col();
    for (a = [0:30:330]) color(a <= 150 + i * 30 ? "#ffb347" : "#3a3a3a")
        translate([KX[i] + LED_R * sin(a), fy(KY) + LED_R * cos(a), T - 0.5]) cylinder(d = 2.3, h = 0.55);
    if (style == 4) color("#f2f2f2") translate([KX[i], fy(KY), T + GAP]) rotate(-40 + i * 35) translate([0, 9, 7.5]) cube([1, 4, 0.2], center = true);
}
