# Panel PCB (v2, untested)

v2 (2026-11-09) follows the final faceplate layout: 5 buttons ON/OFF, IPAD, DJ, EXTRA and BEL (v1 had 4 buttons under the knobs).

One board that replaces the hand wiring: the 4 encoders, the 5 buttons, all 48 ring LEDs, 5 button LEDs and the
MCP23017 sit on it. One 10-wire UEXT cable and one 2-wire 5 V cable go to the Olimex ESP32-POE.

![front and back](preview.png)

## Fit

- Board 162 x 82 mm with 11 mm corner notches, so it clears the back box walls (1.6 mm) and the screw bosses (1 mm).
- The EC11E1834403 bushing is smooth (no M7 thread), so there are no nuts: the PCB is clamped between the encoder bodies,
  which press against the faceplate back, and 8 ledges in the back box (`backbox-pcb.stl`). The PCB front sits 6.5 mm
  behind the faceplate (the EC11E body height). A strip of thin foam tape on the ledges takes up the 0.3 mm play.
  Nothing on the front is taller than the 5 mm tact switches.
- Behind the board there are ~27 mm left for the Olimex and the cables (35 mm box).
- Faceplate for this board: `openscad -D PCB=true -D 'part="faceplate"' 3d/ahm-panel.scad` (`3d/faceplate-pcb.stl`).
  It has light tubes round each LED window so the LEDs don't bleed into each other, and no ring pockets.
- Button caps: `3d/buttoncap.stl`, print 4 in clear/natural PETG. They sit on the switches, flange behind the faceplate,
  and a WS2812B (the same 5050 LED as the rings) under each flange lights the cap.

![section](../3d/render-pcb-fit.png)

## Connections

| J1 UEXT (2x5, back) | Olimex | Use |
|---|---|---|
| 1 | 3.3 V | MCP23017, pull-ups |
| 2 | GND | |
| 3 | GPIO4 | LED data (shifted to 5 V on the board) |
| 4 | GPIO36 | ON/OFF, IPAD, DJ, EXTRA (resistor ladder 0 / 3.3k / 8.2k / 22k; the pull-up is the Olimex's own 10k behind its diode D4) |
| 5 | GPIO16 | I2C SCL (pull-ups 2.2k on the Olimex) |
| 6 | GPIO13 | I2C SDA |

J2 (JST XH, back): 5 V and GND for the LEDs, from the Olimex 5 V pin. The UEXT pin-out was checked against the Olimex
ESP32-POE Rev L schematic.

Firmware: build with `PANEL_PCB 1` (top of `firmware/ahm_panel/panel_io.h`). That moves the ladder to GPIO36 and drives
the button LEDs as pixels 48-52 of the LED chain (BEL, EXTRA, DJ, IPAD, ON/OFF). BEL is on MCP23017 GPB5 (pin 6), active low with
the MCP pull-up.

## Ordering (JLCPCB)

Step-by-step order checklist and the parts to buy separately: [ORDERING.md](ORDERING.md).

- `production/ahm-panel-gerbers.zip`: 2 layers, 1.6 mm, any colour.
- Assembly, top side, Standard PCBA: `production/ahm-panel-bom.csv` + `production/ahm-panel-cpl-jlc.csv`.
  JLCPCB fits everything on the front: the SMD parts, all 53 WS2812B-V5 LEDs (C2874885), the 4 smooth (no-click) ALPS EC11E1834403
  encoders (C361165) and the 4 tact switches (C393938). The last two are through-hole, so JLC hand-solders them.
- `ahm-panel-cpl-jlc.csv` gives the encoders and switches at their body centre (KiCad places them by pin 1).
- Solder yourself: J1 and J2 on the back (`production/hand-solder.csv`).

## Rebuild

```
python3 place.py                      # parts + netlist -> ahm-panel-placed.kicad_pcb, parts.csv
python3 route.py freerouting-2.1.0.jar   # autoroute, GND pours, DRC -> ahm-panel.kicad_pcb, drc.rpt
./export.sh                           # gerbers, drill, placement, BOM -> production/
```

KiCad 7. DRC: 0 unconnected, no copper errors. The remaining warnings are the ring LED courtyards touching (the
pads themselves pass the 0.2 mm clearance check) and library-table notices.
