# Clear button caps

Square 12 mm caps, flat top 1 mm in front of the faceplate, 15 mm square flange behind it.
Printed in clear filament with the label inlaid 0.6 mm in black (Bambu AMS). ON/OFF is on two lines;
every label uses the same letter size: DIN Condensed Bold, 3.4 mm high, EXTRA (the widest) 9 mm wide, letters
thickened 0.06 mm so every line is at least 0.55 mm and every gap at least 0.4 mm (prints with a 0.4 nozzle, 2026-12-03).
The earlier 2.3 mm Carlito letters were too thin to print.

- `buttoncap_print.scad`: source (`-D 'label="DJ"' -D 'part="clear"|"black"'`)
- `stl/cap-<label>-clear.stl` + `stl/cap-<label>-black.stl`: import both in Bambu Studio, answer "Yes" to load as one object
  with parts, set clear + black, print flange down.
- Faceplate: `3d/ahm-panel.scad` with `BTN_SQUARE = true` (12.4 mm square holes), `BTN_LABELS = false`
  (names are on the caps now), `KNOB_LABELS_ABOVE = true`. Exported `3d/faceplate-pcb.stl` + `3d/labels.stl`.
- Renders: `faceplate-front-v8.png` (knob labels INPUT, TRAP, TOOG, SAS), `caps-din-v8.png`, `faceplate-front-square-v7.png`, earlier mockups `cap-mockups-v1.png` ... `caps-onoff-2lines-v6.png`.

`3d/buttoncap.stl` is the old round cap and is superseded by these.
