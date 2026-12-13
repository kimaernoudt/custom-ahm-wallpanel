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
RIDGE_W = 3.25; RIDGE_T = 4; PAD = 10.5;   // ridge (0.75 mm past the PCB edge) + corner columns for the faceplate screws
INS_D = 4.0; INS_L = 7;                    // M3 heat-set insert: blind hole 7 deep in a solid column
LEDGE2 = 2.8;                              // how far the PCB ledges reach under the PCB edge
FOAM_D = 1.4; FOAM_L = 6;                  // foam pocket in each ledge: 2 mm closed-cell foam -> ~0.4 mm squeeze (preload)
POST_GAP = 0.2;                            // ledges + posts: hard stop 0.2 mm under the PCB back
POST_D = 6;                                // Ø6 post at each encoder centre (pins at +-7.5 x, tabs at +-5.6 y)
RIB_W = 8; RIB_H = 6;                      // cross rib carrying the posts, under the pin stubs (z 9)
LIP_T = 5; LIP_REACH = 15;                 // wall-fixing lips on the left and right walls, solid
LIP_Y = [10.5, 79.5];                       // lip from/to (panel y from the bottom), joins the corner columns
LIP_SCREWS = [30, 73];                     // two wall screws per side (panel y from the bottom), above and below the rib
LIP_SX = 8;                                // screw centre from the inner wall face
WALL_SCREW = 4.5; WASHER = 12;             // 4 mm pan-head wall screws with washer
CH = 1;                                    // chamfer on the front outer edge (knocks)

echo(DEPTH = DEPTH, OUTSIDE = [OW, OH]);

module opening(h) translate([SIDE - CLR, SIDE - CLR, 0]) rounded(W + 2 * CLR, H + 2 * CLR, h, R + CLR);

module rbox() {
    difference() {
        union() {
            difference() {
                hull() {
                    rounded(OW, OH, DEPTH - CH, OR);
                    translate([CH, CH, 0]) rounded(OW - 2 * CH, OH - 2 * CH, DEPTH, OR - CH);
                }
                translate([0, 0, -1]) opening(DEPTH + 2);
            }
            // ridge round the opening, just behind the faceplate, with a 45 deg ramp underneath (no support)
            RR = RIDGE_W + CLR;   // ridge width measured from the opening wall
            difference() {
                translate([0, 0, FP_Z - RIDGE_T - RR]) opening(RIDGE_T + RR);
                translate([SIDE + RIDGE_W, SIDE + RIDGE_W, FP_Z - RIDGE_T - 0.01]) cube([W - 2 * RIDGE_W, H - 2 * RIDGE_W, RIDGE_T + 1]);
                // the ramp: inner cut grows from the ridge edge to the wall going down
                hull() {
                    translate([SIDE + RIDGE_W, SIDE + RIDGE_W, FP_Z - RIDGE_T]) cube([W - 2 * RIDGE_W, H - 2 * RIDGE_W, 0.01]);
                    translate([SIDE - CLR, SIDE - CLR, FP_Z - RIDGE_T - RR - 0.01]) cube([W + 2 * CLR, H + 2 * CLR, 0.01]);
                }
            }
            // solid corner columns from the wall to the faceplate (carry the inserts, no overhang)
            intersection() {
                translate([0, 0, 0]) opening(FP_Z);
                for (p = [[0, 0], [W - PAD, 0], [0, H - PAD], [W - PAD, H - PAD]])
                    translate([SIDE - CLR - 1 + (p[0] > 0 ? 1 + CLR : 0), SIDE - CLR - 1 + (p[1] > 0 ? 1 + CLR : 0), 0])
                        translate([p[0], p[1], 0]) cube([PAD + CLR + 1, PAD + CLR + 1, FP_Z]);
            }
            // wall-fixing lips, left and right
            for (sx = [0, 1]) lip(sx);
            // cross rib behind the encoder row, with a post at each encoder centre (takes knob pushes)
            translate([SIDE - CLR - 0.5, SIDE + fy(KY) - RIB_W / 2, 0]) cube([W + 2 * CLR + 1, RIB_W, RIB_H]);
            for (x = KX) translate([SIDE + x, SIDE + fy(KY), 0]) cylinder(d = POST_D, h = PCB_Z - POST_GAP);
            // PCB ledges on the top and bottom walls (same x as the 28.5 mm box, clear of J1 and J2)
            // start inside the wall (the opening is CLR wider than the faceplate) so the ledges join it
            for (x = LEDGES_BOT) rledge(x, SIDE - CLR - 0.5, 1);
            for (x = LEDGES_TOP) rledge(x, SIDE + H + CLR + 0.5, -1);
        }
        // M3 inserts for the faceplate screws: blind holes in the solid columns
        for (p = [[CS, CS], [W - CS, CS], [CS, H - CS], [W - CS, H - CS]])
            translate([SIDE + p[0], SIDE + p[1], FP_Z - INS_L]) cylinder(d = INS_D, h = INS_L + 1);
        // wall screw holes in the lips + cable-tie slots
        for (sx = [0, 1]) for (y = LIP_SCREWS) translate([lipsx(sx), SIDE + y, -1]) cylinder(d = WALL_SCREW, h = LIP_T + 2);
        for (sx = [0, 1]) for (dy = [-4, 4]) translate([lipsx(sx) - 0.9, SIDE + (LIP_SCREWS[0] + LIP_SCREWS[1]) / 2 - 8 + dy - 1.75, -1])
            cube([1.8, 3.5, LIP_T + 2]);
    }
}
function lipsx(sx) = sx == 0 ? SIDE - CLR + LIP_SX : SIDE + W + CLR - LIP_SX;
module lip(sx) {
    x0 = sx == 0 ? SIDE - CLR - 0.5 : SIDE + W + CLR + 0.5 - LIP_REACH - 0.5;
    translate([x0, SIDE + LIP_Y[0], 0]) cube([LIP_REACH + 0.5, LIP_Y[1] - LIP_Y[0], LIP_T]);
    // 45 deg fillet where the lip meets the wall, full length
    translate([sx == 0 ? SIDE - CLR - 0.5 : SIDE + W + CLR + 0.5, SIDE + LIP_Y[0], 0])
        mirror([sx, 0, 0]) rotate([-90, 0, 0]) mirror([0, 1, 0]) linear_extrude(LIP_Y[1] - LIP_Y[0])
            polygon([[0, LIP_T - 0.01], [4.5, LIP_T - 0.01], [0, LIP_T + 4]]);
}
module rledge(x, wy, dir) {
    w = 4 + CLR + 0.5 + LEDGE2;   // from inside the wall to LEDGE2 past the PCB edge (PCB inset 4)
    top = PCB_Z - POST_GAP;
    translate([SIDE + x - LEDGE_L / 2, wy, 0]) mirror([0, dir < 0 ? 1 : 0, 0]) difference() {
        rotate([90, 0, 90]) linear_extrude(LEDGE_L)
            polygon([[0, top], [w, top], [w, top - 3], [0, max(0, top - 3 - w)]]);
        // foam pocket under the PCB edge, solid ends stay as the hard stop
        translate([(LEDGE_L - FOAM_L) / 2, w - LEDGE2, top - FOAM_D]) cube([FOAM_L, LEDGE2 + 1, FOAM_D + 1]);
    }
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
