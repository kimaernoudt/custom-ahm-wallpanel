use <../../3d/ahm-panel.scad>
L = ["ON/OFF","IPAD","DJ","EXTRA","BEL"];
W=170; H=90; T=3; BX=[25,65,65+80/3,65+160/3,145]; BY=68;
CH=5.5; INLAY=0.6; $fn=48;
FONT="Carlito:style=Bold";
module txt(label){ size = len(label) > 4 ? 2.3 : (len(label) > 2 ? 2.8 : 3.4);
  resize([min(9.5, len(label)*size*0.62),0],auto=[false,true]) text(label,size=size,font=FONT,halign="center",valign="center"); }
module sq(s,r,h) linear_extrude(h) offset(r) square(s-2*r,center=true);
color("#1c1d20") difference(){ faceplate(); for(i=[0:4]) translate([BX[i],H-BY,-1]) sq(12.4,1.7,T+2); }
color("#e8e8e8") labels();
for (i=[0:4]) translate([BX[i], H-BY, T+1-CH]) {
  color("#f3ead2") difference(){ union(){sq(15,2,1); sq(12,1.5,CH);} translate([0,0,CH-INLAY]) linear_extrude(1) txt(L[i]); }
  color("#111") translate([0,0,CH-INLAY]) linear_extrude(INLAY) txt(L[i]);
}
