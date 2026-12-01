// Hi-fi knob variations (option 2). Sits on the bushing top; uncut 20 mm shaft.
$fn = 96;
LED_R = 15;
// heights above the faceplate front
BUSH = 2;      // bushing top, guess, measure A - 9.5
TIP  = 10.5;   // shaft tip (20 - 9.5)
HT   = 11.5;   // knob top
module knurl(d, h, n = 36, depth = 0.5) difference() {
    cylinder(d = d, h = h);
    for (a = [0:360 / n:359]) rotate(a) translate([d / 2, 0, 0.8]) rotate(45) cube([depth * 1.4, depth * 1.4, 2 * h], center = true);
}
module hifi(v) {
    if (v == 1) {   // classic: flat skirt + tall knurled cap
        cylinder(d1 = 24, d2 = 23, h = 2.4);
        translate([0, 0, 2.4]) knurl(15, HT - 0.4 - 2.4 - 0.6);
        translate([0, 0, HT - 0.4 - 0.6]) cylinder(d1 = 15, d2 = 13.8, h = 0.6);
    } else if (v == 2) {   // sloped skirt, fine knurl, recessed top disc
        cylinder(d1 = 24, d2 = 19, h = 3.5);
        translate([0, 0, 3.5]) difference() {
            knurl(16, HT - 0.4 - 3.5, 60, 0.35);
            translate([0, 0, HT - 0.4 - 3.5 - 0.6]) cylinder(d = 13, h = 1);
        }
    } else if (v == 3) {   // two step: skirt, ring, smaller cap (70s receiver)
        cylinder(d = 24, h = 1.8);
        translate([0, 0, 1.8]) cylinder(d1 = 19, d2 = 18, h = 2.2);
        translate([0, 0, 4]) knurl(13.5, HT - 0.4 - 4, 30, 0.6);
    } else {   // fluted cap with chamfered skirt
        translate([0, 0, 0]) cylinder(d1 = 22.4, d2 = 24, h = 0.8);
        translate([0, 0, 0.8]) cylinder(d1 = 24, d2 = 22, h = 1.6);
        translate([0, 0, 2.4]) difference() {
            cylinder(d = 16, h = HT - 0.4 - 2.4);
            for (a = [0:24:359]) rotate(a) translate([8.3, 0, -1]) cylinder(d = 2.2, h = 20);
        }
    }
}
module plate() {
    color("#1c1d20") translate([-24, -34, -3]) cube([196, 64, 3]);
}
names = ["2A CLASSIC", "2B SLOPED", "2C RECEIVER", "2D FLUTED"];
split = [2.4, 3.5, 4, 2.4];   // colour change height: skirt below, cap above
skirt = ["#c9c9c4", "#2a2a2a", "#d9d2c3", "#8a1c1c"];
capc  = ["#232323", "#c9c9c4", "#3b2416", "#d8d8d4"];
W="#ececea"; B="#1f1f1f";
color("#1c1d20") translate([-24, -40, -3]) cube([196, 120, 3]);
for (row = [0:1]) for (v = [1:4]) translate([(v - 1) * 50, row * 56, 0]) {
    for (a = [0:30:330]) color(a <= 210 ? "#ffb347" : "#444") translate([LED_R * sin(a), LED_R * cos(a), -0.4]) cylinder(d = 2.4, h = 0.5);
    translate([0, 0, 0.4]) {
        color(row == 0 ? W : B) intersection() { hifi(v); translate([-20, -20, -1]) cube([40, 40, split[v - 1] + 0.99]); }
        color(row == 0 ? B : W) intersection() { hifi(v); translate([-20, -20, split[v - 1] + 0.02]) cube([40, 40, 20]); }
    }
    color("#ddd") translate([0, -24, 0]) linear_extrude(0.3) text(names[v - 1], size = 3.2, halign = "center", font = "Inter:style=Bold");
}
