// Clear SQUARE button cap with black inlaid label (Bambu AMS: part 1 clear, part 2 black).
// Sits on the 6x6x5 mm tact switch; flange behind the 3 mm faceplate; flat top 1 mm proud.
// openscad -D 'label="DJ"' -D 'part="clear"' -o cap.stl buttoncap_print.scad
label = "DJ";
part  = "both";      // clear | black | both
CAP_D = 12; FLANGE_D = 15; FLANGE_T = 1;
STEM  = 6.5 + 3 + 1 - 5 - 1;   // PCB_GAP + faceplate + 1 mm proud - switch - flange = 4.5
H     = FLANGE_T + STEM;
INLAY = 0.6;          // letter depth (3 layers at 0.2)
$fn = 96;
FONT = "DIN Condensed:style=Bold";   // narrow, even strokes, so 3.4 mm letters fit (Kim 2026-12-03)
SIZE = 3.46;   // one letter size for every cap: EXTRA (widest) is 9.0 mm wide, letters 3.4 mm high
module line1(t) offset(delta = 0.06) text(   // +0.06 mm all round: every line >= 0.55 mm, gaps >= 0.4 mm (0.4 nozzle)
  t, size = SIZE, font = FONT, halign = "center", valign = "center");
module txt(){   // ON/OFF on two lines, 1 mm between lines
  if (label == "ON/OFF") { translate([0, 2.2]) line1("ON"); translate([0, -2.2]) line1("OFF"); }
  else line1(label); }
module sq(s, r, h) linear_extrude(h) offset(r) square(s - 2 * r, center = true);
module body() {   // square cap (Kim 2026-12-01): 12 mm, r 1.5 corners, 15 mm square flange keys it in the 12.4 mm square hole
    sq(FLANGE_D, 2, FLANGE_T);
    translate([0, 0, FLANGE_T - 0.01]) sq(CAP_D, 1.5, STEM + 0.01);
}
module letters() translate([0, 0, H - INLAY]) linear_extrude(INLAY) txt();
if (part != "black") color("#fff6dd", 0.8) difference() { body(); translate([0, 0, 0.01]) letters(); }
if (part != "clear") color("#111") letters();
