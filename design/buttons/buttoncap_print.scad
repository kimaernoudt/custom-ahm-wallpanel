// Clear SQUARE button cap with black inlaid label (Bambu AMS: part 1 clear, part 2 black).
// Sits on the 6x6x5 mm tact switch; flange behind the 3 mm faceplate; flat top 1 mm proud.
// openscad -D 'label="DJ"' -D 'part="clear"' -o cap.stl buttoncap_print.scad
label = "DJ";
part  = "both";      // clear | black | both
CAP_D = 12; FLANGE_D = 15; FLANGE_T = 1;
STEM  = 6.5 + 3 + 1 - 5 - 1;   // PCB_GAP + faceplate + 1 mm proud - switch - flange = 4.5
H     = FLANGE_T + STEM;
INLAY = 0.6;          // letter depth (3 layers at 0.2)
TXT_W = 9.0;          // max text width on the 12 mm face
$fn = 96;
FONT = "Carlito:style=Bold";
module line1(t){   // one line, every cap uses the same letter scale: EXTRA (widest) fills 9.4 mm
  W = [["ON",1335],["OFF",1594],["IPAD",1967],["DJ",950],["EXTRA",2703],["BEL",1471]];
  w = [for (e = W) if (e[0] == t) e[1]][0];
  resize([9.4 * w / 2703, 0], auto = [false, true]) text(t, size = 3, font = FONT, halign = "center", valign = "center"); }
module txt(){   // ON/OFF on two lines (cap height ~2.3 mm, 1 mm between lines)
  if (label == "ON/OFF") { translate([0, 1.65]) line1("ON"); translate([0, -1.65]) line1("OFF"); }
  else line1(label); }
module sq(s, r, h) linear_extrude(h) offset(r) square(s - 2 * r, center = true);
module body() {   // square cap (Kim 2026-12-01): 12 mm, r 1.5 corners, 15 mm square flange keys it in the 12.4 mm square hole
    sq(FLANGE_D, 2, FLANGE_T);
    translate([0, 0, FLANGE_T - 0.01]) sq(CAP_D, 1.5, STEM + 0.01);
}
module letters() translate([0, 0, H - INLAY]) linear_extrude(INLAY) txt();
if (part != "black") color("#fff6dd", 0.8) difference() { body(); translate([0, 0, 0.01]) letters(); }
if (part != "clear") color("#111") letters();
