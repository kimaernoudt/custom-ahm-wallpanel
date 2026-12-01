// Knob 2B "sloped" hi-fi, black with white inner disc + white stripes on the skirt (2 colours)
$fn = 96;
LED_R = 15;
HT = 11.5; SK = 3.5;   // total height, skirt height
NSTRIPE = 24;
module knurl(d, h, n, depth) difference() {
    cylinder(d = d, h = h);
    for (a = [0:360 / n:359]) rotate(a) translate([d / 2, 0, 0.8]) rotate(45) cube([depth * 1.4, depth * 1.4, 2 * h], center = true);
}
module skirt() cylinder(d1 = 24, d2 = 19, h = SK);
function rz(z) = 12 - 2.5 * z / SK;   // skirt radius at height z
module stripes() for (a = [0:360 / NSTRIPE:359]) rotate(a) hull() {   // white strips on the sloped face (mockup)
    translate([rz(0.4) + 0.02, 0, 0.4]) cube([0.12, 0.9, 0.01], center = true);
    translate([rz(SK - 0.4) + 0.02, 0, SK - 0.4]) cube([0.12, 0.9, 0.01], center = true);
}
module black() {
    skirt();
    translate([0, 0, SK]) difference() {
        knurl(16, HT - SK, 60, 0.35);
        translate([0, 0, HT - SK - 0.8]) cylinder(d = 13, h = 1);
    }
}
module white() {
    stripes();
    translate([0, 0, HT - 0.8 - 0.01]) cylinder(d = 13, h = 0.6);   // inner disc, 0.2 below the rim
}
module knob() { color("#1b1b1b") black(); color("#f0f0ee") white(); }

view = 0;
if (view == 0) {   // panel, 4 knobs
    color("#1c1d20") translate([-25, -28, -3]) cube([200, 56, 3]);
    for (i = [0:3]) translate([i * 40 + 15, 0, 0]) {
        for (a = [0:30:330]) color(a <= 90 + i * 60 ? "#ffb347" : "#444") translate([LED_R * sin(a), LED_R * cos(a), -0.4]) cylinder(d = 2.4, h = 0.5);
        translate([0, 0, 0.4]) rotate(i * 7) knob();
    }
} else knob();
