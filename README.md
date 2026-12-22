# MMBasic App Launcher

A graphical application launcher for the Colour Maximite 2 (CMM2), Pico Computer 3 and PicoMite HDMI/USB, written entirely in MMBasic.

MMBasic 8.00 brings a growing collection of loadable applications to the Colour Maximite 2 and PicoMite platforms, including classic computer emulators, games, programming environments and utilities. Instead of entering the application path and changing directories manually, select an app from a menu, read its basic instructions and press Enter to launch it.

![MMBasic App Launcher v0.33](screenshots/launcher_v0.33.jpg)

## Features

- One MMBasic program for the CMM2, Pico Computer 3 and supported PicoMite HDMI/USB boards, with automatic platform detection.
- Keyboard-controlled graphical menu at 800 x 600 pixels on the CMM2 and 640 x 480 pixels on the PicoMite platforms.
- Platform-specific application catalogues:
  - CMM2: 39 menu entries (37 loadable applications, the MMBasic console and the ROM Download Manager).
  - PicoMite: 30 menu entries (25 loadable applications, four BASIC programs including the ROM Download Manager, and the MMBasic console).
- App descriptions, hardware and file requirements, key bindings and exit instructions.
- Checks whether app files and selected ROMs or other resources are present.
- Changes to the app's working directory before starting it.
- Optional application arguments, with examples where available.
- Wrap-around navigation between the first and last menu entries.
- Live date and time display in the upper-right corner.
- Memory diagnostics (F6).
- Optimised allocation of the application catalogue in PSRAM on the PicoMite, with a special memory-saving launch procedure for CP/M.
- Restores the launcher display and preserves the selection when a loadable app returns normally.
- Optional automatic launch on power-up or reset on the CMM2.
- Direct access to the MMBasic command prompt.

## Supported platforms

Version 0.33 has been successfully tested on the following three systems:

| Platform | Firmware / application collection | SD card | Launcher resolution | Status |
| --- | --- | --- | --- | --- |
| Colour Maximite 2 G2V2 | MMBasic 8.00.00RC5 | A: | 800 x 600 | Tested |
| Pico Computer 3 (PC3) | PicoMite 8.00.00RC7 | B: | 640 x 480 | Tested |
| PicoMite HDMI/USB (RP2350B) | PicoMite 8.00.00RC7 | B: | 640 x 480 | Tested |

The launcher also contains support for CMM2 Generation 1 and Generation 3 and recognises PicoMiteHDMIUSBWEB, but these variants have not yet been tested. PicoCalc and other PicoMite variants are not supported by this release.

The CMM2 generation setting in the source is currently set to 2. Change `CONST GENERATION = 2` to 1 or 3 for the corresponding CMM2 hardware. This setting is manual; the choice between the CMM2 and PicoMite catalogues is automatic.

## Requirements

- MMBasic 8.00 firmware for your hardware and the matching application collection installed in the root of the SD card, with its original directory structure.
- Keyboard and a display supporting the required resolution.
- On the PicoMite platforms, enabled PSRAM is required. The launcher checks whether PSRAM is available.
- For most PicoMite apps, set the display resolution to 640 x 480. Sound and network applications also require the corresponding audio and/or WiFi configuration.

Firmware and application downloads:

- [Peter Mather's CMM2 releases](https://github.com/UKTailwind/CMM2V1.5/releases) — `CMM2_Programs_8.00.00RC5.zip`
- [Peter Mather's PicoMite releases](https://github.com/UKTailwind/PicoMite/releases) — `PicoMite_Programs-8.00.00RC7.zip`

Please refer to the original `README.txt`, `GETTING_STARTED.txt` and App User Guide supplied with the appropriate collection for the detailed requirements of each application.

**Important:** The launcher itself is portable MMBasic source code, but the native `.app` binaries are platform-specific. Use the CMM2 application collection on the CMM2 and the PicoMite collection on the Pico Computer 3 or supported PicoMite HDMI/USB boards.

### WiFi support

The PicoMiteHDMIUSB firmware variant without WiFi cannot run cURL, Internet Radio or the ROM Download Manager. These entries are marked as incompatible and cannot be launched on that platform. On WiFi-capable systems, the network must still be configured before using these programs.

## Installation

1. Extract the application collection for your platform directly into the root of the SD card, preserving all folders.
2. Copy the launcher to the root of the SD card as `AppLauncher.bas`.
3. At the MMBasic command prompt, enter the appropriate command:

**Colour Maximite 2:**

```basic
RUN "A:/AppLauncher.bas"
```

**Pico Computer 3 / PicoMite HDMI/USB:**

```basic
RUN "B:/AppLauncher.bas"
```

The launcher detects the platform and selects the corresponding application catalogue and graphics mode. It does not modify persistent firmware settings by itself.

### Optional: automatic startup on the CMM2

Copy the supplied `AUTORUN.BAS` to the root of the CMM2 SD card. It contains:

```basic
RUN "A:/AppLauncher.bas"
```

Enable automatic startup at the MMBasic command prompt:

```basic
OPTION AUTORUN ON
```

Reset or power-cycle the CMM2 to start the launcher automatically. This has been tested with MMBasic 8.00.00RC5, including after running another BASIC program.

To disable automatic startup:

```basic
OPTION AUTORUN OFF
```

If you already use an `AUTORUN.BAS` file, back it up before replacing it. The supplied autostart file is intended for the CMM2; these automatic startup instructions have not been verified on the PicoMite platforms.

## Keyboard controls

| Key | Action |
| --- | --- |
| Up / Down | Select an application; wrap around at the beginning or end of the list |
| Page Up / Page Down | Navigate one page at a time |
| Home / End | First / last menu entry |
| Enter | Launch the selected application |
| F1 | Show full application information |
| F2 | Edit start arguments |
| F5 | Refresh the display and selected app's file checks |
| F6 | Show memory diagnostics |
| Esc / F10 | Exit to the MMBasic command prompt |

In the argument editor, F3 copies the example, F4 clears the input, Backspace deletes a character, Enter accepts the arguments and Esc cancels. Arguments are kept during the current launcher session only. For command-line utilities, Enter first opens the argument editor if arguments are required; press Enter again in the main menu to launch.

### Returning from an application

The right-hand information panel shows the documented exit procedure for each app. For example, in the C64 emulator, Ctrl+Alt+Del resets the emulated computer, whereas Ctrl+Alt+End returns to the launcher. Other apps can have different exit commands.

The MMBasic Console entry, Esc and F10 leave the launcher. Run it again from the command prompt, or reset the CMM2 if automatic startup is enabled.

### CP/M on the PicoMite platforms

CP/M requires a contiguous block of 89 KB of SRAM. To free this memory, the launcher clears its variables before starting CP/M without arguments and restarts the launcher after CP/M exits. Press any key when prompted to return to the menu.

Unlike an ordinary app return, this resets the menu selection and the stored arguments. Starting CP/M with additional arguments uses the normal launch procedure and may still fail if there is not enough contiguous SRAM.

### ROMs and additional files

The launcher checks the presence of selected resource files, not their contents, integrity or licence status. Missing optional ROMs are warnings and do not necessarily prevent an application from running.

The ROM Download Manager menu entry starts the `roms.bas` utility supplied with the official application collection. It requires the corresponding network configuration and utilities. Use ROMs and game data only where you have permission to do so. As this is a separate BASIC program, run the launcher again when finished.

## Current status

Version 0.33 extends the original CMM2 App Launcher into a cross-platform launcher for MMBasic 8.00.

The launcher has been successfully tested on the CMM2 G2V2, Pico Computer 3 and PicoMite HDMI/USB (RP2350B). Extensive testing on the Pico Computer 3 has included classic computer emulators, games, MicroPython, BASIC examples and the ROM Download Manager. The SRAM issue previously encountered when starting CP/M on the PC3 has also been resolved for the default launch without arguments.

Not all applications, argument combinations, ROM checks or hardware variants have been tested individually.

Bug reports and feedback are welcome, especially from CMM2 Generation 1 and Generation 3 owners and PicoMiteHDMIUSBWEB users. Please include the hardware and firmware variant, MMBasic firmware version, launcher version and steps to reproduce the issue.

## Credits and license

MMBasic App Launcher by Manfred Becker (ManiB).

Thanks to Geoff Graham and Peter Mather for MMBasic and the Colour Maximite, and to Peter and the developers of the loadable applications. The app descriptions and controls are based on the documentation and ROM managers supplied with the CMM2 8.00.00RC5 and PicoMite 8.00.00RC7 application collections.

The launcher is provided under the MIT License (see [LICENSE](LICENSE)). It is an independent community project. The firmware, loadable apps, ROM manager, ROMs and game data are not included here and are subject to their own respective licenses.

Project updates: [Manfred's microcontroller blog](https://mikrocontroller.bplaced.net/wordpress/).
