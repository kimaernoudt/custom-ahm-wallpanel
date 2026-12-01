// Button cap style study for the panel PCB faceplate. Design only, not yet the print files.
// openscad -D 'style=2' -o x.png buttons.scad
use <../ahm-panel.scad>
style = 1;   // 1 flat (current) | 2 dome | 3 dish | 4 lit icons | 5 square | 6 bezel ring
$fn = 96;
W = 170; H = 90; T = 3;
BX = [25, 65, 65 + 80 / 3, 65 + 160 / 3, 145];
BY = 68;
function fy(y) = H - y;

module icon(i) {   // 2D, about 7 mm
    if (i == 0) {      // power
        difference() { circle(3.4); circle(2.5); translate([-1.3, 0]) square([2.6, 4]); }
        translate([-0.45, 0]) square([0.9, 4]);
    } else if (i == 1) {   // tablet
        difference() { offset(0.8) square([5, 6.6], center = true); offset(0.3) square([4.6, 5.4], center = true); }
        translate([0, -3.35]) circle(0.35);
    } else if (i == 2) {   // record / DJ
        difference() { circle(3.6); circle(2.9); }
        difference() { circle(2.1); circle(1.5); }
        circle(0.6);
    } else if (i == 3) {   // plus / extra
        square([1, 6.4], center = true); square([6.4, 1], center = true);
    } else {               // bell
        translate([0, -2.6]) {
            hull() { translate([0, 4.6]) circle(1.8); translate([-3.2, 0.6]) square([6.4, 0.1]); }
            translate([-3.6, 0]) square([7.2, 0.8]);
            translate([0, -0.5]) circle(0.8);
        }
    }
}

// cap above the faceplate front (z = 0 is the front face)
module cap(i) {
    if (style == 1) cylinder(d = 12, h = 1);
    else if (style == 2) intersection() {   // low dome, 2.5 mm proud
        cylinder(d = 12, h = 3);
        translate([0, 0, 2.5 - 12]) sphere(r = 12);
    }
    else if (style == 3) difference() {     // finger dish, chamfered rim, 2 mm proud
        cylinder(d1 = 12, d2 = 11, h = 2);
        translate([0, 0, 2 + 14 - 0.8]) sphere(r = 14);
    }
    else if (style == 4) difference() {     // flat, icon engraved 0.8 mm (thin wall lights up brighter)
        cylinder(d = 12, h = 1.5);
        translate([0, 0, 0.7]) linear_extrude(1) icon(i);
    }
    else if (style == 5) translate([0, 0, 0]) linear_extrude(1.5, scale = 0.94)   // square soft key
        offset(2) square(8, center = true);
    else if (style == 6) cylinder(d = 10.5, h = 0.6);   // sits low inside a raised ring
}

module plate() {
    difference() {
        union() {
            if (style == 5) difference() { faceplate(); for (x = BX) translate([x, fy(BY), -1]) cylinder(d = 13, h = T + 2); }
            else faceplate();
            if (style == 6) for (x = BX) translate([x, fy(BY), T]) difference() {
                cylinder(d1 = 17, d2 = 15, h = 1.6); translate([0, 0, -1]) cylinder(d = 12.4, h = 4);
            }
        }
        if (style == 5) for (x = BX) translate([x, fy(BY), -1]) linear_extrude(T + 2) offset(2.2) square(8, center = true);
    }
}

color("#1c1d20") plate();
color("#e8e8e8") labels();
for (i = [0:4]) color("#fff4d6", 0.92) translate([BX[i], fy(BY), T]) cap(i);
