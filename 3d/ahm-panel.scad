// AHM cafe wall panel: faceplate + surface-mount back box
// Units: mm. Render a single part with:  openscad -D 'part="faceplate"' -o faceplate.stl ahm-panel.scad
// part = "faceplate" | "labels" | "backbox" | "buttoncap" | "assembly"
part = "assembly";
PCB = false;          // true = faceplate for the panel PCB (pcb/): light baffles instead of ring pockets

$fn = 64;

// ---- overall ----
W = 170;            // width (4 knobs at 40 mm so the 37 mm LED rings fit)
H = 90;             // height
R = 4;              // corner radius
T = 3;              // faceplate thickness

// ---- controls (x from left, y from top, like the 2D drawing) ----
KX     = [25, 65, 105, 145];
KNOBS  = ["INPUT", "TRAP", "TOOG", "SAS"];   // order on the panel (Kim 2026-12-02)
BX     = [25, 65, 65 + 80 / 3, 65 + 160 / 3, 145];   // final layout (2026-10-22): 5 buttons
BTNS   = ["ON/OFF", "IPAD", "DJ", "EXTRA", "BEL"];
KY     = 30;        // knob centre from top
BY     = 68;        // button centre from top
KNOB_LABELS_ABOVE = true;   // INPUT/TRAP/TOOG/SAS above the encoders (2026-12-01)
BTN_SQUARE = true;  // square button caps (design/buttons/buttoncap_print.scad)
BTN_LABELS = false; // names under the buttons (false: names are on the clear caps, 2026-12-01)
ENC_D  = 7.4;       // EC11 M7 bushing hole (+0.4 print clearance)
BTN_D  = 12.4;      // 12 mm panel push button (+0.4)
LED_R  = 15;        // LED radius on a 12-LED WS2812 ring (37 mm OD)
LED_D  = 2.4;       // LED window
RING_POCKET_D = 38.5;   // pocket on the back for the LED ring PCB
RING_POCKET_T = 1.2;
ENGRAVE = 0.6;      // label depth
// panel PCB version: the EC11E1834403 bushing has no thread, so the PCB is clamped instead of hanging on nuts:
// the encoder bodies press against the faceplate back, ledges in the back box hold the PCB from behind.
PCB_GAP  = 6.5;     // PCB front to faceplate back (EC11E body height)
PCB_T    = 1.6;
PCB_IN   = 4;       // PCB edge inset from the box outline (162 x 82 mm board)
LEDGE    = 2.8;     // how far a ledge reaches under the PCB edge
LEDGE_PLAY = 0.3;   // ledge top this much below the PCB back, so the faceplate screws pull everything tight
// ledges on the long edges; on the bottom edge they stay clear of J1 (x 36-62) and J2 (x 118-132)
LEDGES_TOP = [30, 70, 100, 140];   // x positions on the top wall
LEDGES_BOT = [25, 80, 105, 150];   // x positions on the bottom wall
LEDGE_L  = 10;
BAFFLE_D = 4.2;     // light tube round each ring LED window, stops bleed between LEDs
CAP_D = 12;         // translucent cap on a 6x6 mm, 5 mm tact switch
CAP_FLANGE_D = 15;
CAP_FLANGE_T = 1;
SW_H = 5;

// ---- screws ----
CS  = 6;            // corner screw inset
SCREW_D = 3.4;      // M3 clearance
CSK_D   = 6.6;      // countersink head

// ---- back box ----
D      = PCB ? 28.5 : 35;   // box depth (wall to faceplate). PCB version: minimum depth with the Olimex inside (2026-12-02)
WALL   = 2.4;
FLOOR  = 3;         // back wall (against the room wall)
BOSS_D = 8;
INSERT_D = 4.0;     // M3 heat-set insert (use 2.8 for self-tapping M3)
INSERT_L = 6;
CABLE_D  = 20;      // Ethernet cable through the wall
KEY_BIG  = 8.5;     // keyhole head
KEY_SLOT = 4.2;     // keyhole slot (for ~4 mm wall screws)
KEY_X    = 40;      // keyholes at W/2 +/- KEY_X
KEY_Y    = PCB ? H - 15 : H / 2 + 12;   // keyhole centre (model y). PCB version: high up, clear of the Olimex

// ---- Olimex ESP32-POE inside the PCB-version box (option A, 2026-12-02) ----
// sizes from Olimex's own KiCad files (github.com/OLIMEX/ESP32-POE, Rev J and newer): board 80 x 28 x 1.6,
// three 2.2 mm (M2) holes, RJ45 (Wurth 7499211002A, ~13.6 high) on one short end, 5.7 mm past the board edge.
// The Olimex lies with its parts towards the panel PCB, RJ45 pointing left (seen from the front),
// so the PoE patch cable comes through the wall hole and plugs in sideways.
OLX_LEN = 80; OLX_W = 28; OLX_T = 1.6;
OLX_END = 80.7;     // panel x of the board's RJ45 end (board runs from here to x 160.7)
OLX_TOP = 29.8;     // panel y (from top) of the board's long edge
OLX_HOLES = [[2.56, 27.325], [25.42, 27.325], [7.386, 77.363]];   // Olimex (x across, y along from the far end)
OLX_POST_H = 2;     // board bottom this far above the floor; floor windows take the RJ45/cap pins and the microSD
OLX_POST_D = 5.5;
OLX_SCREW_D = 1.7;  // M2 self-tapping screw, 6 mm
OLX_CABLE = [44, 48];   // cable hole centre (panel x, y from top): left of the RJ45, room for the plug

function fy(y) = H - y;   // convert "from top" to model y

module rounded(w, h, t, r) {
    linear_extrude(t) offset(r) offset(-r) square([w, h]);
}

module label_text(h) {
    for (i = [0:3])
        translate([KX[i], KNOB_LABELS_ABOVE ? fy(KY - 19) : fy(KY + 25), 0])   // above: baseline 11 mm from top, clear of the LED ring
            linear_extrude(h) text(KNOBS[i], size = 4, font = "Inter:style=Bold",
                                   halign = "center", spacing = 1.12);
    if (BTN_LABELS) for (i = [0:4]) {
        translate([BX[i], fy(BY + 11.5), 0])
            linear_extrude(h) text(BTNS[i], size = 3.2, font = "Inter:style=Bold",
                                   halign = "center", spacing = 1.12);
    }
    // white strip between INPUT + ON/OFF and the rest, and a frame round BEL
    translate([45 - 0.3, fy(81), 0]) cube([0.6, 72, h]);
    translate([BX[4], BTN_LABELS ? fy(71) : fy(BY), 0]) linear_extrude(h) difference() {
        s = BTN_LABELS ? 22 : 20;
        square([s, s], center = true); square([s - 0.8, s - 0.8], center = true);
    }
}

module led_windows(d, h, z) {
    for (i = [0:3]) for (a = [0:30:330])
        translate([KX[i] + LED_R * sin(a), fy(KY) + LED_R * cos(a), z]) cylinder(d = d, h = h);
}

module faceplate() {
    difference() {
        union() {
            rounded(W, H, T, R);
            // PCB version: tubes on the back reach down to 0.6 mm above the LEDs (1.6 mm high)
            if (PCB) led_windows(BAFFLE_D, PCB_GAP - 2.2, -(PCB_GAP - 2.2));
        }
        if (PCB) led_windows(LED_D, PCB_GAP + T, -PCB_GAP);
        for (i = [0:3]) {
            // encoder shaft
            translate([KX[i], fy(KY), -1]) cylinder(d = ENC_D, h = T + 2);
            // LED windows
            for (a = [0:30:330])
                translate([KX[i] + LED_R * sin(a), fy(KY) + LED_R * cos(a), -1])
                    cylinder(d = LED_D, h = T + 2);
            // pocket for the LED ring on the back
            if (!PCB) translate([KX[i], fy(KY), -0.01]) cylinder(d = RING_POCKET_D, h = RING_POCKET_T);
        }
        for (i = [0:4]) translate([BX[i], fy(BY), -1])   // buttons: square 12.4 mm holes for the square clear caps (2026-12-01)
            if (BTN_SQUARE) linear_extrude(T + 2) offset(1.7) square(BTN_D - 3.4, center = true);
            else cylinder(d = BTN_D, h = T + 2);
        // corner screws, countersunk from the front
        for (p = [[CS, CS], [W - CS, CS], [CS, H - CS], [W - CS, H - CS]])
            translate([p[0], p[1], 0]) {
                translate([0, 0, -1]) cylinder(d = SCREW_D, h = T + 2);
                translate([0, 0, T - (CSK_D - SCREW_D) / 2]) cylinder(d1 = SCREW_D, d2 = CSK_D, h = (CSK_D - SCREW_D) / 2 + 0.01);
            }
        // engraved labels on the front face
        translate([0, 0, T - ENGRAVE]) label_text(ENGRAVE + 0.01);
    }
}

// labels as a separate body, for a white inlay on multi-material printers
module labels() { translate([0, 0, T - ENGRAVE]) label_text(ENGRAVE); }

// PCB version: translucent button cap (print in clear PETG/PLA), sits on the tact switch, flange behind the faceplate
module buttoncap() {
    stem = PCB_GAP + T + 1 - SW_H - CAP_FLANGE_T;   // stands 1 mm proud of the front
    cylinder(d = CAP_FLANGE_D, h = CAP_FLANGE_T);
    translate([0, 0, CAP_FLANGE_T]) cylinder(d = CAP_D, h = stem);
}

module keyhole() {
    translate([0, 0, -1]) {
        cylinder(d = KEY_BIG, h = FLOOR + 2);
        translate([-KEY_SLOT / 2, 0, 0]) cube([KEY_SLOT, 9, FLOOR + 2]);
        translate([0, 9, 0]) cylinder(d = KEY_SLOT, h = FLOOR + 2);
    }
}

// ledges that carry the panel PCB from behind, with a 45 degree gusset so they print without support
LEDGE_TOP_Z = D - PCB_GAP - PCB_T - LEDGE_PLAY;
module ledge(x, wall_y, dir) {   // dir +1 = ledge grows towards +y (bottom wall), -1 = towards -y (top wall)
    w = LEDGE + (PCB_IN - WALL);   // from the inner wall to LEDGE past the PCB edge
    translate([x - LEDGE_L / 2, wall_y, 0]) mirror([0, dir < 0 ? 1 : 0, 0])
        rotate([90, 0, 90]) linear_extrude(LEDGE_L)
            polygon([[0, LEDGE_TOP_Z], [w, LEDGE_TOP_Z], [w, LEDGE_TOP_Z - 1.2], [0, LEDGE_TOP_Z - 1.2 - w]]);
}
module pcb_ledges() {
    for (x = LEDGES_BOT) ledge(x, WALL - 0.01, 1);         // bottom of the panel = model y 0
    for (x = LEDGES_TOP) ledge(x, H - WALL + 0.01, -1);    // top of the panel
}

// Olimex hole (x across, y along from the far end) -> model [x, y]
function olx_pt(h) = [OLX_END + OLX_LEN - h[1], fy(OLX_TOP + h[0]), 0];
module olimex_posts() for (h = OLX_HOLES) translate(olx_pt(h)) cylinder(d = OLX_POST_D, h = FLOOR + OLX_POST_H);
// windows in the floor under the Olimex: RJ45 pins + overhang, electrolytic cap leads, microSD on the underside
module olimex_windows() {
    translate([OLX_END - 5, fy(OLX_TOP + 26.5), -1]) cube([27, 16.5, FLOOR + 2]);      // RJ45 (x 75.7-102.7)
    translate([OLX_END + 25, fy(OLX_TOP + 24), -1]) cube([18, 20, FLOOR + 2]);        // electrolytic caps leads
    translate([OLX_END + 57, fy(OLX_TOP + 22), -1]) cube([17, 16, FLOOR + 2]);        // microSD
}
// simple Olimex stand-in for the fit renders
module olimex_dummy() {
    z = FLOOR + OLX_POST_H;
    translate([OLX_END, fy(OLX_TOP + OLX_W), z]) {
        color("#2b5fb0") difference() {
            cube([OLX_LEN, OLX_W, OLX_T]);
            for (h = OLX_HOLES) translate([OLX_LEN - h[1], OLX_W - h[0], -1]) cylinder(d = 2.2, h = 4);
        }
        color("#c8c8c8") translate([-5.7, OLX_W - 26.18, OLX_T]) cube([22, 16, 13.6]);          // RJ45
        color("#222") translate([80 - 34.18 - 4.45, OLX_W - 24.15, OLX_T]) cube([8.9, 20.3, 9.1]);  // UEXT
        color("#333") for (x = [6.5, 21.5]) translate([80 - 41, OLX_W - x, OLX_T]) cylinder(d = 6.3, h = 11);  // caps
        color("#555") translate([60, 4, OLX_T]) cube([18, 20, 3.2]);                          // ESP32 module
        color("#ffb000") translate([-30, OLX_W - 18.18 - 6, OLX_T + 1]) cube([24.3, 12, 13]);  // patch plug (illustration)
    }
}

module backbox() {
    difference() {
        union() {
            difference() {
                rounded(W, H, D, R);
                translate([WALL, WALL, FLOOR]) rounded(W - 2 * WALL, H - 2 * WALL, D, max(R - WALL, 0.5));
            }
            // screw bosses for the faceplate
            for (p = [[CS, CS], [W - CS, CS], [CS, H - CS], [W - CS, H - CS]])
                translate([p[0], p[1], 0]) cylinder(d = BOSS_D, h = D);
            if (PCB) { pcb_ledges(); olimex_posts(); }
        }
        if (PCB) for (h = OLX_HOLES) translate(olx_pt(h)) translate([0, 0, 1]) cylinder(d = OLX_SCREW_D, h = FLOOR + OLX_POST_H);
        for (p = [[CS, CS], [W - CS, CS], [CS, H - CS], [W - CS, H - CS]])
            translate([p[0], p[1], D - INSERT_L]) cylinder(d = INSERT_D, h = INSERT_L + 1);
        // wall-mount keyholes (screw heads slide up into the slot)
        for (s = [-1, 1]) translate([W / 2 + s * KEY_X, KEY_Y, 0]) keyhole();
        // Ethernet cable entry from the wall
        if (PCB) translate([OLX_CABLE[0], fy(OLX_CABLE[1]), -1]) cylinder(d = CABLE_D, h = FLOOR + 2);
        else translate([W / 2, H / 2 - 10, -1]) cylinder(d = CABLE_D, h = FLOOR + 2);
        if (PCB) olimex_windows();
        // optional bottom cable notch for surface-run cable
        translate([W / 2 - 6, -1, FLOOR + 2]) cube([12, WALL + 2, 9]);
    }
}

// cut away everything in front of the button centre line (for the "pcbfit" section view)
module cut() difference() { children(); translate([-1, -1, -1]) cube([W + 2, fy(BY) + 1, D + 20]); }

if (part == "olimexfit") {   // back box with the Olimex in place, no faceplate
    color("#3a3d42") backbox(); olimex_dummy();
}
else if (part == "olimexsection") {   // section through the RJ45, panel PCB and faceplate in place
    difference() { union() {
        color("#3a3d42") backbox(); olimex_dummy();
        color("#1f7a3a") translate([4, 4, D - PCB_GAP - PCB_T]) cube([W - 8, H - 8, PCB_T]);
        color("#1c1d20") translate([0, 0, D]) faceplate();
    } translate([-1, fy(OLX_TOP + 10), -5]) cube([W + 2, H, 60]); }
}
else if (part == "faceplate") faceplate();
else if (part == "labels") labels();
else if (part == "backbox") backbox();
else if (part == "buttoncap") buttoncap();
else if (part == "pcbfit") {   // section through the button row: faceplate, PCB clamped between encoder bodies and box ledges
    color("#3a3d42") cut() backbox();
    color("#1c1d20") cut() translate([0, 0, D]) faceplate();
    // PCB 1.6 mm, notched corners for the bosses
    color("#1f7a3a") cut() translate([0, 0, D - PCB_GAP - 1.6]) linear_extrude(1.6) difference() {
        translate([4, 4]) square([W - 8, H - 8]);
        for (p = [[0, 0], [W - 11, 0], [0, H - 11], [W - 11, H - 11]]) translate(p) square(11);
    }
    for (i = [0:3]) {
        color("#9aa0a6") cut() translate([KX[i] - 6, fy(KY) - 6.5, D - PCB_GAP]) cube([12, 13, PCB_GAP]);   // EC11E body
        color("#c8c8c8") cut() translate([KX[i], fy(KY), D - PCB_GAP]) cylinder(d = 7, h = PCB_GAP + T + 2);
    }
    for (i = [0:4]) {
        color("#e0e0e0") cut() translate([BX[i] - 3, fy(BY) - 3, D - PCB_GAP]) cube([6, 6, SW_H]);
        color("#f2f2f2") cut() translate([BX[i], fy(BY), D - PCB_GAP + SW_H]) buttoncap();
    }
}
else {
    color("#3a3d42") backbox();
    color("#1c1d20") translate([0, 0, D]) faceplate();
    color("#e6e6e6") translate([0, 0, D]) labels();
}
