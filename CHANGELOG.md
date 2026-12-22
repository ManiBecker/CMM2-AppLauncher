# Changelog

## v0.33 — 2026-12-22

Cross-platform release: MMBasic App Launcher now supports the CMM2 and selected PicoMite platforms.

### Added

- Extended automatic platform detection to PicoMiteHDMIUSB (including RP2350B) and PicoMiteHDMIUSBWEB.
- Added platform-specific WiFi compatibility checks. cURL, Internet Radio and the ROM Download Manager are marked as unavailable on PicoMiteHDMIUSB without WiFi.
- Added a PSRAM availability check before allocating the application catalogue on PicoMite.

### Verified

- Successfully tested on Colour Maximite 2 G2V2, Pico Computer 3 (PC3) and PicoMiteHDMIUSB (RP2350B).
- CMM2 G1, CMM2 G3 and PicoMiteHDMIUSBWEB have not yet been tested.

### Documentation

- Renamed the project from CMM2 App Launcher to MMBasic App Launcher.
- Updated the README with platform-specific installation instructions, requirements, keyboard controls and compatibility information.

## v0.32 — 2026-12-22

Development build: menu improvements and CP/M memory fix.

- Added wrap-around navigation: Up on the first entry selects the last entry, and Down on the last entry selects the first.
- Added a live date and time display in the upper-right corner, updated while the menu is idle.
- Added a memory-saving launch procedure for CP/M on the PicoMite: release launcher variables to make room for the required contiguous 89 KB of SRAM before starting CP/M without arguments.
- Restart the launcher after leaving CP/M through this special launch procedure. The menu selection and stored arguments are reset; launching CP/M with arguments may still encounter memory limitations.
- Successful testing on the Pico Computer 3, including the default CP/M launch.

## v0.31 — 2026-12-22

Development build: PicoMite SRAM optimisation.

- Fixed a variable-name conflict between `platform` and `platform$` by renaming the string variable to `platform_name$`.
- Consolidated the application catalogue into one large string array to allow automatic allocation in PSRAM, reducing internal SRAM usage.
- Switch to MODE 1 before launching native PicoMite apps to free additional memory; restore the graphical menu mode after an app returns.
- Added F6 to display MMBasic memory diagnostics.
- Successfully launched numerous emulators, games, MicroPython and BASIC examples on the Pico Computer 3. The ROM Download Manager was also tested successfully.
- CP/M still required a larger contiguous SRAM block; addressed in v0.32.

## v0.30 — 2026-12-21

Development build: initial Pico Computer 3 support.

- Added automatic detection of the CMM2 and PicoMitePC3 firmware.
- Added a separate catalogue for the PicoMite 8.00.00RC7 application collection with 30 menu entries: 25 native applications, four BASIC programs and the MMBasic console.
- Retained the 39-entry CMM2 catalogue for the CMM2 8.00.00RC5 application collection.
- Adapted the graphical layout to 640 x 480 on the PicoMite, while preserving the 800 x 600 CMM2 layout.
- Added platform-specific SD card paths (A: on CMM2, B: on PicoMite), working-directory handling and RUN argument handling.
- Added F1 for full application information.
- Added BASIC examples for neural networks and SQL to the PicoMite catalogue.
- Initial hardware testing identified a variable-name conflict and insufficient internal SRAM for many PicoMite apps; addressed in subsequent development builds.

## v0.20 — 2026-12-20

First planned public development release.

- Expanded the information panel with descriptions, requirements, keyboard controls and exit instructions.
- Added selected ROM and resource file checks.
- Added the ROM Download Manager entry.
- Added optional start arguments and examples.
- Added Page Up/Down, Home/End, F2, F5 and F10 controls.
- Added hardware generation information and a configurable generation setting.
- Prepared the display mode for the web browser and restored the launcher display on return.
- Added optional automatic startup using AUTORUN.BAS.

## v0.10 — 2026-12-20

Initial working prototype.

- Graphical two-column menu with 37 loadable apps and the MMBasic console.
- Cursor-key navigation, launch with Enter and exit with Esc.
- Automatic working-directory changes and app file checks.
- Successfully tested C64 launch and return on a CMM2 G2V2.
