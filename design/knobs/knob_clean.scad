// AHM panel knob, CLEAN version: NO pointer, NO ticks, NO position markers (endless encoders, LED ring shows value).
// Same body, fit and bore as knob_print.scad. Black body + white top disc only. Units mm.
// Two bodies for a 2-colour print: part="black" and part="white" (load both into Bambu Studio as one object).
// Print upright, skirt on the plate, no supports (the bore is a vertical hole).
part = "black";
$fn = 120;

// ---- encoder (ALPS EC11E1834403, on the panel PCB) ----
SHAFT   = 20;     // shaft length from the square encoder body (measured by Kim)
BUSH    = 5;      // bushing height from the square body (GUESS: measure!)
BUSH_D  = 7.6;    // pocket for the smooth bushing (7 mm + clearance)
SHAFT_D = 6.4;    // 6 mm D shaft + print clearance (6.15 was too tight, Kim 2026-12-03)
FLAT    = 4.8;    // across the flat (4.5 + clearance; 4.6 was too tight)
FACE_T  = 3;      // faceplate: its back touches the encoder body
AIR     = 0.4;    // skirt above the faceplate front

// ---- knob ----
CAP_D1 = 15.6; CAP_D2 = 13.2;   // tapered cap
TIP  = SHAFT - FACE_T - AIR;   // shaft tip above the knob base (16.6)
STOP = BUSH - FACE_T - AIR;    // bushing top above the knob base (1.6): the knob rests here
TOPW = 0.8;                    // top wall above the shaft (0.2 air + 0.8)
HT   = TIP + 0.2 + TOPW;       // knob height from its base (17.6) = 18 mm in front of the faceplate
EDGE = 1.5;                    // straight bottom edge of the skirt (Kim: thicker)
SK   = EDGE + 4;               // skirt height (edge + flare); the flare ends on the cap diameter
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
module topdisc() translate([0, 0, HT - INL]) cylinder(d = DISC, h = INL + 0.01);
module bore() {
    translate([0, 0, -0.01]) cylinder(d = BUSH_D, h = STOP + 0.01);                   // bushing pocket
    translate([0, 0, STOP - 0.01]) intersection() {                                   // D bore up to the tip
        cylinder(d = SHAFT_D, h = TIP + 0.2 - STOP);
        translate([-SHAFT_D / 2, -SHAFT_D / 2, 0]) cube([FLAT, SHAFT_D, TIP]);
    }
    translate([0, 0, -0.01]) cylinder(d1 = BUSH_D + 0.8, d2 = BUSH_D, h = 0.4);       // entry chamfer
}


if (part == "black") difference() { body(); bore(); topdisc(); }
else if (part == "white") topdisc();
else if (part == "preview") { color("#1b1b1b") difference() { body(); bore(); topdisc(); } color("#f0f0ee") topdisc(); }
