// symmetric knobs, no position marker (endless encoders: the LED ring shows the level)
module knob() {
    if ($style == 1) {   // fluted bakelite, 22 mm, 8 mm tall, domed top
        cylinder(d = 22, h = 1.8);
        translate([0, 0, 1.8]) difference() {
            cylinder(d1 = 20, d2 = 17, h = 6.2);
            for (a = [0:20:340]) rotate(a) translate([10.6, 0, -1]) cylinder(d = 2.6, h = 9);
        }
    } else if ($style == 2) {   // stepped hi-fi: wide low skirt + knurled cap
        cylinder(d1 = 24, d2 = 23, h = 2.2);
        translate([0, 0, 2.2]) difference() {
            cylinder(d = 15, h = 5.5);
            for (a = [0:10:350]) rotate(a) translate([7.6, 0, 0.6]) cylinder(d = 0.9, h = 6, $fn = 6);
        }
    } else if ($style == 3) {   // flat disc, centred shallow dish, 6 mm tall
        difference() {
            cylinder(d = 22, h = 6);
            translate([0, 0, 6 + 20 - 1]) sphere(r = 20);
            translate([0, 0, 5.9]) rotate_extrude() translate([11, 0]) circle(0.6);
        }
    } else {   // record: low disc with concentric grooves on top, 5 mm tall
        difference() {
            cylinder(d1 = 23, d2 = 22, h = 5);
            for (r = [3:1.6:10]) translate([0, 0, 4.6]) rotate_extrude() translate([r, 0]) circle(0.45);
        }
    }
}
