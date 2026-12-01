// Knob 2B-R, after Kim's reference photo: tapered knurled black cap, white top disc,
// flared black skirt with fine white ticks (no numbers: endless encoder). 2 colours.
$fn = 120;
LED_R = 15;
HT = 11.5;     // top above the faceplate (uncut shaft)
SK = 3.2;      // skirt height
NT = 48;       // ticks, every 4th long
function rz(z) = 12 - 1.6 * pow(z / SK, 0.6) * 2.2;   // flared (concave) skirt radius
module skirt() rotate_extrude() polygon(concat([[0, 0]], [for (i = [0:10]) [rz(i / 10 * SK), i / 10 * SK]], [[0, SK]]));
module cap() difference() {
    cylinder(d1 = 16, d2 = 13.4, h = HT - SK);
    for (a = [0:6:359]) rotate(a) translate([7.9, 0, -0.5]) rotate([0, -6.5, 0]) cylinder(d = 0.9, h = HT, $fn = 8);
    translate([0, 0, HT - SK - 0.7]) cylinder(d = 11.4, h = 1);
}
module ticks() for (i = [0:NT - 1]) rotate(i * 360 / NT) hull() {
    z1 = i % 4 == 0 ? 0.35 : 0.35;
    z2 = i % 4 == 0 ? SK - 0.9 : SK * 0.45;
    translate([rz(z1) + 0.03, 0, z1]) cube([0.12, 0.45, 0.01], center = true);
    translate([rz(z2) + 0.03, 0, z2]) cube([0.12, 0.45, 0.01], center = true);
}
module knob() {
    color("#1b1b1b") { skirt(); translate([0, 0, SK]) cap(); }
    color("#f0f0ee") { ticks(); translate([0, 0, HT - 0.7]) cylinder(d = 11.4, h = 0.5); }
}
view = 0;
if (view == 0) {
    color("#1c1d20") translate([-25, -28, -3]) cube([200, 56, 3]);
    for (i = [0:3]) translate([i * 40 + 15, 0, 0]) {
        for (a = [0:30:330]) color(a <= 90 + i * 60 ? "#ffb347" : "#444") translate([LED_R * sin(a), LED_R * cos(a), -0.4]) cylinder(d = 2.4, h = 0.5);
        translate([0, 0, 0.4]) knob();
    }
} else knob();
