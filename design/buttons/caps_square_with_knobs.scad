use <../../3d/ahm-panel.scad>
L = ["ON/OFF","IPAD","DJ","EXTRA","BEL"];
W=170; H=90; T=3; BX=[25,65,65+80/3,65+160/3,145]; BY=68;
CH=5.5; INLAY=0.6; $fn=48;
FONT="Carlito:style=Bold";
module line1(t){   // one line, every cap uses the same letter scale: EXTRA (widest) fills 9.4 mm
  W = [["ON",1335],["OFF",1594],["IPAD",1967],["DJ",950],["EXTRA",2703],["BEL",1471]];
  w = [for (e = W) if (e[0] == t) e[1]][0];
  resize([9.4 * w / 2703, 0], auto = [false, true]) text(t, size = 3, font = FONT, halign = "center", valign = "center"); }
module txt(label){   // ON/OFF on two lines (cap height ~2.3 mm, 1 mm between lines)
  if (label == "ON/OFF") { translate([0, 1.65]) line1("ON"); translate([0, -1.65]) line1("OFF"); }
  else line1(label); }
module sq(s,r,h) linear_extrude(h) offset(r) square(s-2*r,center=true);
color("#1c1d20") difference(){ faceplate(); for(i=[0:4]) translate([BX[i],H-BY,-1]) sq(12.4,1.7,T+2); }
color("#e8e8e8") labels();
for (i=[0:4]) translate([BX[i], H-BY, T+1-CH]) {
  color("#f3ead2") difference(){ union(){sq(15,2,1); sq(12,1.5,CH);} translate([0,0,CH-INLAY]) linear_extrude(1) txt(L[i]); }
  color("#111") translate([0,0,CH-INLAY]) linear_extrude(INLAY) txt(L[i]);
}
use <../knobs/knob_print.scad>
KX=[25,65,105,145]; KY=30;
for (i=[0:3]) translate([KX[i], H-KY, T+0.4]) { color("#1b1b1b") difference(){ body(); topdisc(); } color("#f0f0ee") { tickview(); topdisc(); } }
for (i=[0:3]) for (a=[0:30:330]) color(a <= 90 + i*60 ? "#ffb347" : "#2a2a2a") translate([KX[i]+15*sin(a), H-KY+15*cos(a), T-0.45]) cylinder(d=2.4,h=0.5,$fn=16);
