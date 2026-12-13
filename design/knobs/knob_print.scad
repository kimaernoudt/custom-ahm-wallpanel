// AHM panel knob, hi-fi style (Kim's reference), printable. Units mm.
// Two bodies for a 2-colour print: part="black" and part="white" (load both into Bambu Studio as one object).
// part="grooves" = single-colour version with 0.6 mm tick grooves + top recess to paint white.
// Print upright, skirt on the plate, no supports (the bore is a vertical hole).
part = "black";
$fn = 120;

// ---- encoder (ALPS EC11E1834403, on the panel PCB) ----
SHAFT   = 18;     // shaft length from the square encoder body: tip 15 mm in front of the faceplate (Kim ruler photo 2026-12-13)
BUSH    = 5;      // bushing height from the square body (GUESS: measure!)
BUSH_D  = 7.8;    // pocket for the bushing collar (7.6 too tight to seat fully, 2026-12-13)
SHAFT_D = 6.25;   // 6 mm D shaft + print clearance (6.15 too tight, 6.4 too loose: Kim 2026-12-13)
FLAT    = 4.7;    // across the flat (4.6 too tight, 4.8 too loose)
FACE_T  = 3;      // faceplate: its back touches the encoder body
AIR     = 0.4;    // skirt above the faceplate front

// ---- knob ----
CAP_D1 = 15.6; CAP_D2 = 13.2;   // tapered cap
TIP  = SHAFT - FACE_T - AIR;   // shaft tip above the knob base (16.6)
STOP = BUSH - FACE_T - AIR;    // bushing top above the knob base (1.6): the knob rests here
TOPW = 0.8;                    // top wall above the shaft (0.2 air + 0.8)
HT   = TIP + 0.2 + TOPW;       // knob height from its base (15.6) = 16 mm in front of the faceplate
EDGE = 1.5;                    // straight bottom edge of the skirt (Kim: thicker)
SK   = EDGE + 4;               // skirt height (edge + flare); the flare ends on the cap diameter
NT   = 36;                     // ticks, every 3rd long (Kim option B 2026-12-13: fewer, bolder, prints cleaner)
TW   = 0.8;                    // tick width: 2 nozzle lines (0.4 printed as dots)
LE   = 3;                      // every LE-th tick is long
T0 = 0;    TSHORT = 1.0; TLONG = 1.8;   // ticks start right at the outer edge of the flare
INL  = 0.6;                    // white inlay depth
DISC = 10.6;                   // white top disc

function rz(z) = z <= EDGE ? 12 : CAP_D1 / 2 + (12 - CAP_D1 / 2) * pow(1 - (z - EDGE) / (SK - EDGE), 2);   // bell curve, tangent to the cap at the top   // straight edge, then the flare (24 mm)
module skirt(off = 0) rotate_extrude() polygon(concat([[0, -0.01]], [[12 - 0.35 - off, -0.01], [12 - off, 0.35]],
    [[12 - off, EDGE]], [for (i = [1:20]) [rz(EDGE + i / 20 * (SK - EDGE)) - off, EDGE + i / 20 * (SK - EDGE)]], [[0, SK + 0.01]]));
module cap() {
    h = HT - SK;
    difference() {
        // body with a rounded top rim (r 0.8)
        rotate_extrude() hull() {
            square([0.01, h]);
            square([CAP_D1 / 2, 0.01]);
            translate([CAP_D2 / 2 - 0.5, h - 0.5]) circle(0.5, $fn = 24);   // small rounded top edge, flush with the cap
        }
        // fine knurl: 72 shallow V grooves, all the way up through the top edge (no plain band)
        for (a = [0:5:359]) rotate(a) hull() {
            translate([CAP_D1 / 2 + 0.53, 0, 0]) rotate(45) cube(0.75, center = true);   // groove depth fades to 0 where the flare meets the cap
            translate([CAP_D2 / 2 + 0.12, 0, h + 0.5]) rotate(45) cube(0.75, center = true);
        }
    }
}
module body() union() { skirt(); translate([0, 0, SK - 0.01]) cap(); }
module ticks() intersection() {
    difference() { skirt(); skirt(INL); }
    for (i = [0:NT - 1]) rotate(i * 360 / NT)
        translate([0, -TW / 2, EDGE + T0]) cube([20, TW, i % LE == 0 ? TLONG : TSHORT]);
}
module topdisc() translate([0, 0, HT - INL]) cylinder(d = DISC, h = INL + 0.01);
module bore() {
    translate([0, 0, -0.01]) cylinder(d = BUSH_D, h = STOP + 0.01);                   // bushing pocket
    translate([0, 0, STOP - 0.01]) intersection() {                                   // D bore up to the tip
        cylinder(d = SHAFT_D, h = TIP + 0.2 - STOP);
        translate([-SHAFT_D / 2, -SHAFT_D / 2, 0]) cube([FLAT, SHAFT_D, TIP]);
    }
    translate([0, 0, -0.01]) cylinder(d1 = BUSH_D + 0.8, d2 = BUSH_D, h = 0.4);       // entry chamfer
}

module tickview() for (i = [0:NT - 1]) rotate(i * 360 / NT) hull() {   // preview-only stand-in for ticks()
    z2 = EDGE + T0 + (i % LE == 0 ? TLONG : TSHORT);
    translate([rz(EDGE + T0) + 0.03, 0, EDGE + T0]) cube([0.1, TW, 0.01], center = true);
    translate([rz(z2) + 0.03, 0, z2]) cube([0.1, TW, 0.01], center = true);
}

if (part == "black") difference() { body(); bore(); ticks(); topdisc(); }
else if (part == "white") { ticks(); topdisc(); }
else if (part == "grooves") difference() { body(); bore(); ticks(); topdisc(); }
else if (part == "section") difference() { union() { color("#222") difference() { body(); bore(); ticks(); topdisc(); } color("#eee") { ticks(); topdisc(); } } translate([0, -20, -1]) cube([20, 40, 30]); }

else if (part == "preview") { color("#1b1b1b") difference() { body(); bore(); topdisc(); } color("#f0f0ee") { tickview(); topdisc(); } }
else if (part == "panel") {
    color("#1c1d20") translate([-25, -28, -3 - AIR]) cube([200, 56, 3]);
    for (i = [0:3]) translate([i * 40 + 15, 0, 0]) {
        for (a = [0:30:330]) color(a <= 90 + i * 60 ? "#ffb347" : "#444") translate([15 * sin(a), 15 * cos(a), -AIR - 0.4]) cylinder(d = 2.4, h = 0.5);
        color("#1b1b1b") body(); color("#f0f0ee") { tickview(); topdisc(); }
    }
}
if (part == "halfcut") {
    difference() { union() { color("#1b1b1b") difference() { body(); bore(); topdisc(); } color("#f0f0ee") { tickview(); topdisc(); } } translate([-20, -40, -1]) cube([40, 40, 30]); }
    // the encoder under it: faceplate, bushing, shaft
    color("#2a2b2f") translate([-14, 0, -AIR - FACE_T]) difference() { cube([28, 2, FACE_T]); translate([14 - 3.7, -1, -1]) cube([7.4, 4, FACE_T + 2]); }
    color("#bdbdbd") translate([0, 0, -AIR - FACE_T]) difference() { cylinder(d = 7, h = BUSH); translate([-5, -10, -1]) cube([10, 10, 10]); }
    color("#e2e2e2") translate([0, 0, -AIR - FACE_T]) difference() { cylinder(d = 6, h = SHAFT); translate([-5, -10, -1]) cube([10, 10, 30]); }
}
if (part == "section2d") {   // true cross-section through the axis
    color("#1b1b1b") projection(cut = true) rotate([90, 0, 0]) difference() { body(); bore(); ticks(); topdisc(); }
    color("#e8e8e4") projection(cut = true) rotate([90, 0, 0]) { ticks(); topdisc(); }
    color("#2a2b2f") translate([0, -AIR - FACE_T]) { translate([-16, 0]) square([16 - 3.7, FACE_T]); translate([3.7, 0]) square([12.3, FACE_T]); }
    color("#8fa3b8") translate([-3.5, -AIR - FACE_T]) square([7, BUSH]);
    color("#c5d3e0") translate([-3, -AIR - FACE_T + BUSH]) square([6, SHAFT - BUSH]);
    color("#9aa0a6") translate([-6, -AIR - FACE_T - 4]) square([12, 4]);
}
if (part == "secblack") projection(cut = true) rotate([90, 0, 0]) difference() { body(); bore(); ticks(); topdisc(); }
if (part == "secwhite") projection(cut = true) rotate([90, 0, 0]) { ticks(); topdisc(); }
