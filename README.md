# MMBasic App Launcher

A graphical application launcher for the Colour Maximite 2 (CMM2), Pico Computer 3 and PicoMite HDMI/USB written entirely in MMBasic.

MMBasic 8.00 brings a growing collection of loadable applications to the CMM2, including classic computer emulators, games, programming environments and utilities. Instead of entering the application path and changing directories manually, select an app from a menu, read its basic instructions and press Enter to launch it.

![CMM2 App Launcher v0.20 running on a Generation 2 Version 2 CMM2](screenshots/launcher_v0.33.jpg)

## Features

- Keyboard-controlled graphical menu at 800 x 600 pixels.
- 39 menu entries: 37 loadable applications, the MMBasic console and the ROM Download Manager.
- App descriptions, hardware and file requirements, key bindings and exit instructions.
- Checks whether app files and selected ROMs or other resources are present.
- Changes to the app's working directory before starting it.
- Optional application arguments, with examples where available.
- Restores the launcher display and preserves the selection when a loadable app returns normally.
- Optional automatic launch on power-up or reset.
- Direct access to the MMBasic command prompt.

## Requirements

- Colour Maximite 2 with MMBasic 8.00.00RC5 (tested on Generation 2 Version 2).
- The matching CMM2 application collection installed in the root of the SD card, with its original directory structure.
- Keyboard and a display supporting the launcher's 800 x 600 graphics mode.

Firmware and application downloads are available from [Peter Mather's CMM2 releases](https://github.com/UKTailwind/CMM2V1.5/releases). Please refer to the original app README and App User Guide for the detailed requirements of each application.

The launcher includes generation information for G1, G2 and G3. The generation setting in the source is currently set to 2. Change `CONST GENERATION = 2` to 1 or 3 for the corresponding hardware. This setting is manual; G1 and G3 compatibility is not yet verified.

## Installation

1. Extract the CMM2 application collection directly into the root of the SD card (drive A:), preserving all folders.
2. Copy `AppLauncher.bas` to the root of the SD card.
3. At the MMBasic command prompt, enter:

```basic
RUN "A:/AppLauncher.bas"
```

The launcher does not modify firmware settings by itself.

### Optional: automatic startup

Copy the supplied `AUTORUN.BAS` to the root of the SD card. It contains:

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

If you already use an AUTORUN.BAS file, back it up before replacing it.

## Keyboard controls

| Key | Action |
| --- | --- |
| Up / Down | Select an application |
| Page Up / Page Down | Navigate one page at a time |
| Home / End | First / last menu entry |
| Enter | Launch the selected application |
| F2 | Edit start arguments |
| F5 | Refresh the display and selected app's file checks |
| Esc / F10 | Exit to the MMBasic command prompt |

In the argument editor, F3 copies the example, F4 clears the input, Backspace deletes a character, Enter accepts the arguments and Esc cancels. Arguments are kept during the current launcher session only. For command-line utilities, Enter first opens the argument editor if arguments are required; press Enter again in the main menu to launch.

### Returning from an application

The right-hand information panel shows the documented exit procedure for each app. For example, in the C64 emulator, Ctrl+Alt+Del resets the emulated computer, whereas Ctrl+Alt+End returns to the launcher. Other apps can have different exit commands.

The MMBasic Console entry, Esc and F10 leave the launcher. Run it again from the command prompt, or reset the CMM2 if automatic startup is enabled.

### ROMs and additional files

The launcher checks the presence of selected resource files, not their contents, integrity or licence status. Missing optional ROMs are warnings and do not necessarily prevent an application from running.

The ROM Download Manager menu entry starts the `roms.bas` utility supplied with the official application collection. It requires the corresponding network configuration and utilities. Use ROMs and game data only where you have permission to do so. As this is a separate BASIC program, run the launcher again when finished.

## Current status

Version 0.20 is an early development release. The graphical menu, launching the C64 emulator, returning to the launcher, access to the MMBasic prompt and automatic startup after reset have been tested on a CMM2 G2V2. Not all applications, argument combinations, ROM checks or CMM2 generations have been tested.

Bug reports and feedback are welcome, especially from Generation 1 and Generation 3 owners. Please include the CMM2 generation, MMBasic firmware version, launcher version and steps to reproduce the issue.

## Credits and license

CMM2 App Launcher by Manfred Becker (ManiB).

Thanks to Geoff Graham and Peter Mather for MMBasic and the Colour Maximite, and to Peter and the developers of the loadable applications. The app descriptions and controls are based on the documentation and ROM manager supplied with the CMM2 8.00.00RC5 application collection.

The launcher is provided under the MIT License (see [LICENSE](LICENSE)). It is an independent community project. The firmware, loadable apps, ROM manager, ROMs and game data are not included here and are subject to their own respective licenses.

Project updates: [Manfred's microcontroller blog](https://mikrocontroller.bplaced.net/wordpress/).
