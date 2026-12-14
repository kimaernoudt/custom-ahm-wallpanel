// Recessed back box (2026-12-02 mockup v3): faceplate sits 19 mm deep inside 10 mm thick walls,
// screwed into an inner ridge. Open back: the Olimex goes in the hole in the wall.
// Uses the PCB-version faceplate from ahm-panel.scad unchanged.
// openscad -D 'part="box"' -o backbox-recessed.stl ahm-panel-recessed.scad
include <ahm-panel.scad>   // brings faceplate(), sizes (W, H, T, CS, PCB_GAP, ...); its own part is switched off below
part = "none";
PCB = true;
part2 = "assembly";   // box | assembly | front | section

SIDE   = 10;          // side wall thickness (low infill)
CLR    = 0.3;         // faceplate clearance in the opening
OW = W + 2 * SIDE; OH = H + 2 * SIDE;
OR = 6;               // outer corner radius
RECESS = 19;          // faceplate front to rim front (knobs 18 mm)
BEHIND = 11;          // wall to panel PCB back (room for the J1 ribbon plug)
PCB_Z  = BEHIND;                           // PCB back
FP_Z   = PCB_Z + PCB_T + PCB_GAP;          // faceplate back
DEPTH  = FP_Z + T + RECESS;                // total off the wall
RIDGE_W = 3.5; RIDGE_T = 4; PAD = 10.5;    // ridge + corner pads for the faceplate screws
INS_D = 4.0; INS_L = 5;                    // M3 heat-set insert
LEDGE2 = 2.8;                              // how far the PCB ledges reach under the PCB edge
KEYS = [55, 135];                          // keyholes in the top wall (panel x)
// 2026-12-14 Kim: printed box stays as it is, only add wall-screw lips on the left and right walls
LIP_T = 5; LIP_REACH = 12;                 // solid lip on the wall face, 5 mm thick, 12 mm in from the side wall
LIP_Y = [20, 70];                          // lip from/to (panel y from the bottom), between the corner pads
LIP_SCREWS = [27, 63];                     // two screws per side (panel y from the bottom)
LIP_SX = 4.1;                              // screw centre 13.8 mm from the outer edge (Kim: more to the outside); Ø8 head passes the recess wall with 0.1 mm, small notch in the ridge
WALL_SCREW = 4.5;                          // 4 mm pan-head wood screw
HEAD_D = 8.2;                              // clearance for the Ø8 pan head (no washer); ends at the opening wall, no cut into it

echo(DEPTH = DEPTH, OUTSIDE = [OW, OH]);

module opening(h) translate([SIDE - CLR, SIDE - CLR, 0]) rounded(W + 2 * CLR, H + 2 * CLR, h, R + CLR);

module rbox() {
    difference() {
        union() {
            difference() {
                rounded(OW, OH, DEPTH, OR);
                translate([0, 0, -1]) opening(DEPTH + 2);
            }
            // ridge round the opening, just behind the faceplate
            translate([0, 0, FP_Z - RIDGE_T]) difference() {
                opening(RIDGE_T);
                translate([SIDE + RIDGE_W, SIDE + RIDGE_W, -1]) cube([W - 2 * RIDGE_W, H - 2 * RIDGE_W, RIDGE_T + 2]);
            }
            for (p = [[0, 0], [W - PAD, 0], [0, H - PAD], [W - PAD, H - PAD]])
                translate([SIDE + p[0], SIDE + p[1], FP_Z - RIDGE_T]) cube([PAD, PAD, RIDGE_T]);
            // PCB ledges on the top and bottom walls (same x as the 28.5 mm box, clear of J1 and J2)
            // start inside the wall (the opening is CLR wider than the faceplate) so the ledges join it
            for (x = LEDGES_BOT) rledge(x, SIDE - CLR - 0.5, 1);
            for (x = LEDGES_TOP) rledge(x, SIDE + H + CLR + 0.5, -1);
            for (sx = [0, 1]) lip(sx);
        }
        // M3 inserts for the faceplate screws
        for (p = [[CS, CS], [W - CS, CS], [CS, H - CS], [W - CS, H - CS]])
            translate([SIDE + p[0], SIDE + p[1], FP_Z - INS_L]) cylinder(d = INS_D, h = INS_L + 1);
        // wall screw holes in the lips
        for (sx = [0, 1]) for (y = LIP_SCREWS) translate([lipsx(sx), SIDE + y, -1]) {
            cylinder(d = WALL_SCREW, h = LIP_T + 2);
            // flat seat for the Ø8 pan head through the fillet + notch in the ridge so head and driver pass from the front
            translate([0, 0, LIP_T + 1]) cylinder(d = HEAD_D, h = FP_Z - LIP_T);
        }
        // keyholes in the back face of the top wall: head pocket 9 mm deep, slot upwards
        for (x = KEYS) translate([SIDE + x, OH - SIDE / 2 - 1.5, 0]) {
            translate([0, 0, -1]) cylinder(d = KEY_SLOT, h = 3.5);
            translate([-KEY_SLOT / 2, 0, -1]) cube([KEY_SLOT, 4, 3.5]);
            translate([0, 0, 2.5]) cylinder(d = KEY_BIG, h = 4);
            translate([-KEY_BIG / 2, 0, 2.5]) cube([KEY_BIG, 4, 4]);
            translate([0, 4, 2.5]) cylinder(d = KEY_BIG, h = 4);
            translate([0, 4, -1]) cylinder(d = KEY_SLOT, h = 3.5);
        }
    }
}
function lipsx(sx) = sx == 0 ? SIDE - CLR + LIP_SX : SIDE + W + CLR - LIP_SX;
module lip(sx) {
    x0 = sx == 0 ? SIDE - CLR - 0.5 : SIDE + W + CLR - LIP_REACH;
    translate([x0, SIDE + LIP_Y[0], 0]) cube([LIP_REACH + 0.5, LIP_Y[1] - LIP_Y[0], LIP_T]);
    // 45 deg fillet where the lip meets the side wall
    translate([sx == 0 ? SIDE - CLR - 0.5 : SIDE + W + CLR + 0.5, SIDE + LIP_Y[0], 0])
        mirror([sx, 0, 0]) rotate([-90, 0, 0]) mirror([0, 1, 0]) linear_extrude(LIP_Y[1] - LIP_Y[0])
            polygon([[0, LIP_T - 0.01], [3.5, LIP_T - 0.01], [0, LIP_T + 3.5]]);
}
module rledge(x, wy, dir) {
    w = 4 + CLR + 0.5 + LEDGE2;   // from inside the wall to LEDGE2 past the PCB edge (PCB inset 4)
    top = PCB_Z - LEDGE_PLAY;
    translate([SIDE + x - LEDGE_L / 2, wy, 0]) mirror([0, dir < 0 ? 1 : 0, 0])
        rotate([90, 0, 90]) linear_extrude(LEDGE_L)
            polygon([[0, top], [w, top], [w, top - 1.2], [0, top - 1.2 - w]]);
}
module knob() { color("#1a1a1a") cylinder(d = 22, h = 16); color("#eee") translate([0, 0, 16]) cylinder(d = 10.6, h = 2); }
module inside_parts() {
    translate([SIDE, SIDE, 0]) {
        color("#1f7a3a") translate([0, 0, PCB_Z]) linear_extrude(PCB_T) difference() {
            translate([4, 4]) square([W - 8, H - 8]);
            for (p = [[4, 4], [W - 11, 4], [4, H - 11], [W - 11, H - 11]]) translate(p) square(7);
        }
        color("#1c1d20") translate([0, 0, FP_Z]) faceplate();
        color("#e6e6e6") translate([0, 0, FP_Z]) labels();
        for (x = KX) translate([x, fy(KY), FP_Z + T]) knob();
        for (x = BX) color("#e8eef0", 0.9) translate([x - 6, fy(BY) - 6, FP_Z + T]) cube([12, 12, 1.5]);
    }
}
if (part2 == "box") rbox();
else if (part2 == "front") color("#3a3d42") rbox();
else if (part2 == "section") difference() {
    union() { color("#3a3d42") rbox(); inside_parts(); }
    translate([-1, SIDE + fy(KY), -1]) cube([OW + 2, OH, DEPTH + 30]);
}
else if (part2 == "assembly") { color("#3a3d42") rbox(); inside_parts(); }
