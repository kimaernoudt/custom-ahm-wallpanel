# Custom AHM Wallpanel

![Faceplate](design/buttons/faceplate-front-square-v7.png)

## What it is
A wall controller for the Allen & Heath **AHM-16** audio matrix in the café. It gives the café hands-on control without an iPad:
4 knobs with LED rings and 5 lit buttons. One PoE network cable gives it both power and network.

## What it can do
| Control | Does |
|---|---|
| INPUT knob | level of the active scene's source (IPAD input 1, DJ input 3, EXTRA input 5) |
| TRAP / SAS knobs | control groups 1 / 2 |
| TOOG knob | zone 3 |
| IPAD / DJ / EXTRA | recall scenes 2 / 3 / 4 |
| ON/OFF | amps on/off: mutes a spare input, and AHM GPO 1 follows that mute |
| BEL | plays track 1 on the stereo player |

- **LED rings** show the live level, also when it's changed from System Manager or an iPad. Red = muted. Blinking or a circling amber dot = waiting for the AHM.
- **Web control:** a built-in web page where you set everything without reprogramming: AHM IP, panel IP (fixed or DHCP), what each knob and button controls, labels, step size, ring brightness, password. It also has a live status page.
- **Network updates:** new firmware goes over the network, no cable to the Olimex needed.
- Settings survive power cuts. A watchdog restarts the panel if the firmware ever hangs.

## Architecture
```
 AHM-16  ◄── TCP 51325 (A&H control protocol) ──►  Olimex ESP32-POE  ── UEXT ribbon ──►  panel PCB
 192.168.100.91                                    192.168.100.96                         4 encoders + LED rings
                                                   firmware + web page                    5 buttons + LEDs
            PoE switch ── power + network ──────►                                         MCP23017 I/O expander
```
- **Olimex ESP32-POE**: the brain. It runs the firmware, the web page and the TCP link to the AHM.
- **Panel PCB** ([`pcb/`](pcb/)): encoders, buttons, 52 WS2812 LEDs and an MCP23017, connected to the Olimex with one UEXT cable. The LEDs get 5 V from the Olimex.
- **Firmware** ([`firmware/ahm_panel/`](firmware/ahm_panel/)): sends level, mute, scene and playback commands, and listens to the AHM so the rings follow changes made elsewhere.
- **Enclosure** ([`3d/`](3d/)): 3D-printed faceplate, button caps, knobs and a surface-mount back box.

## How to use it
**Day to day:** turn a knob, press a scene button. That's it.

**Web control:** go to **http://192.168.100.96/** and log in with **admin** / **ahmpanel**. Change settings and press *Save and restart*. Status (connection, levels, firmware version) is at **/status**.

**Café network:** there's no DHCP, so the panel has a fixed IP, 192.168.100.96. The AHM is at 192.168.100.91. From firmware v4 (next update), with DHCP ticked, the panel falls back to that fixed IP after 10 s if no DHCP server answers.

**One-time AHM setting for ON/OFF:** in System Manager, set GPO 1 to follow the mute of the input in ON/OFF's "Input / track" field on the web page (default 16).

**Factory reset:** hold **BUT1** on the Olimex while powering up.

**Update the firmware over the network** (PoE stays in). Both files are in [`firmware/bin/`](firmware/bin/):
```
python3 espota.py -i 192.168.100.96 -a ahmpanel -f update-ota-v3.app.bin
```

**Flash over USB** (first time only, or if the panel can't be reached):
1. **Unplug PoE first.** The plain ESP32-POE isn't isolated, so never have PoE and USB in at the same time.
2. `python3 -m pip install --user esptool`
3. `python3 -m esptool --chip esp32 --port /dev/cu.usbserial-XXX write-flash 0x0 first-flash-usb.merged.bin`
4. Plug PoE back in, then do the network update above.

**Build it yourself:** Arduino IDE, board "OLIMEX ESP32-PoE", library Adafruit NeoPixel. See [firmware/ahm_panel/README.md](firmware/ahm_panel/README.md).

**Test without the panel:** `python3 tools/virtual_panel.py 192.168.100.91` opens a simulator with the same knobs and buttons. It needs Python with Tk: on a Mac, use Homebrew Python and `brew install python-tk`.

## Repo map
| Folder | Contents |
|---|---|
| [`firmware/`](firmware/) | panel firmware, test sketches, ready-made `.bin` files |
| [`pcb/`](pcb/) | panel PCB (KiCad, gerbers, JLCPCB assembly files) |
| [`3d/`](3d/) | faceplate, back box, button caps (STL + OpenSCAD, Bambu P1S plate) |
| [`design/`](design/) | faceplate drawings, knob, button and back box designs |
| [`tools/`](tools/) | simulator and fake AHM for testing without hardware |
| [`wiring/`](wiring/) | the earlier hand-wired version |
| [`docs/`](docs/) | AHM protocol notes and **[LEARNINGS.md](docs/LEARNINGS.md)** (pitfalls we hit) |
| [PARTS-LIST.md](PARTS-LIST.md) | what to buy |
