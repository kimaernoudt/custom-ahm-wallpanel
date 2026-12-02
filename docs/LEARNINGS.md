# Learnings

Things we found out the hard way, so nobody has to again.

## AHM protocol (real AHM-16, firmware V1.61)
- **Level requests need the parameter byte.** The AHM answers `F0 00 00 1A 50 12 01 00 0N 01 0B 17 CH F7`. It does **not** answer the short form without `17`, although mute requests (`0N 01 09 CH`) do work without it. The offline System Manager answers neither, so this only showed up on the real AHM. The firmware sends both forms.
- **Don't treat silence as a dead link.** The panel used to drop the connection after 15 s without data, which caused reconnects every few seconds that looked like reboots. Now it only drops on a failed write or when the AHM closes the socket.
- **Relative steps always work.** NRPN parameter `0x20` (`BN 06 7F` up, `BN 06 3F` down) changes a level without knowing it. The knobs use this until the real level is known.
- **No GPO command in the TCP protocol.** ON/OFF works by muting a spare input, and the AHM's GPO 1 follows that mute (set in System Manager).
- **ON/OFF and input 16:** muting input 16 showed up as input 15 in System Manager, while every other channel number matched. Probably 15/16 are a stereo-linked pair (not confirmed). Use an unlinked spare input; it can be set on the web page.
- No metering over TCP. Level sensing is only possible through a GPO or a dummy mute.

## Network
- **The café has no DHCP.** Firmware up to v3 had no fallback, so a panel set to DHCP was unreachable there. Café builds default to a fixed IP, 192.168.100.96. From v4 (source only, not yet built or tested): with DHCP ticked, the panel uses the fixed IP from its settings if DHCP gives no address within 10 s.
- Raising `SETTINGS_VERSION` in `settings.h` makes the panel replace its stored settings with the built-in defaults on the next boot, so you don't need to hold BUT1.
- After one USB flash, all updates go over the network with `espota.py` (port 3232, password = panel password).
- On the bench, the panel got 192.168.8.212 from the home router by DHCP. That address means nothing on the café network.

## Hardware
- **Plain ESP32-POE (not ISO): never connect USB and PoE at the same time.** Unplug PoE, flash on USB, unplug USB, then plug PoE back in.
- PoE budget on the plain ESP32-POE is about 4 W total. Keep ring brightness modest.
- On laptop USB alone, the board with its LED rings can make the USB port drop out ("Device not configured"). That's a power issue, not a crash.
- J1 (UEXT) is on the back of the panel PCB. A ribbon plugged in from the front mirrors the pins. J2 +5 V is the square pad. Check a photo before powering up.

## Tools
- `python3 -m serial.tools.miniterm /dev/cu.usbserial-XXX 115200` shows the boot log. The first line `rst:0x…` gives the reset reason.
- Homebrew Python blocks `pip install` (PEP 668). Use `--user --break-system-packages` or a venv.
- Apple's built-in `/usr/bin/python3` has an old Tk that draws the simulator's faders blank.
- esptool 5 renamed `write_flash` to `write-flash`. The old name still works, with a warning.
