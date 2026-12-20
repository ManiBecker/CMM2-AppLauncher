' CMM2 App Launcher V0.20
' For MMBasic 8.00.00RC5 - app collection by Peter Mather
' App information adapted from the RC5 README and roms.bas.
' V0.10 tested on CMM2 Generation 2 Version 2 by ManiB.
' Set GENERATION below to match your hardware (1, 2 or 3).
' Install in the SD card root. No AUTORUN setting is changed.

OPTION EXPLICIT
CONST GENERATION = 2
CONST APP_COUNT = 39
CONST ROW_COUNT = 19

DIM INTEGER sel=1, first=1, i, k
DIM STRING appName$(APP_COUNT), appDir$(APP_COUNT), appFile$(APP_COUNT)
DIM STRING appCat$(APP_COUNT), appGen$(APP_COUNT), appInfo$(APP_COUNT)
DIM STRING appReq$(APP_COUNT), appKeys$(APP_COUNT), appExit$(APP_COUNT)
DIM STRING appExample$(APP_COUNT), appKind$(APP_COUNT), appArgs$(APP_COUNT)
DIM STRING key$, target$, status$, runError$
DIM INTEGER statusColour

CHDIR "A:/"
MODE 1
FONT 1
COLOUR RGB(WHITE),RGB(BLACK)

FOR i=1 TO APP_COUNT
  READ appName$(i),appDir$(i),appFile$(i),appCat$(i),appGen$(i)
  READ appInfo$(i),appReq$(i)
  READ appKeys$(i),appExit$(i),appExample$(i),appKind$(i)
  IF appFile$(i)="sql.app" THEN
    appExample$(i)="computers.db "+CHR$(34)+"SELECT name FROM computer"+CHR$(34)
  ENDIF
NEXT i

DO
  DrawMenu
  DO
    key$=INKEY$
    PAUSE 20
  LOOP UNTIL key$<>""
  k=ASC(key$)
  SELECT CASE k
    CASE 128
      sel=MAX(1,sel-1)
    CASE 129
      sel=MIN(APP_COUNT,sel+1)
    CASE 134
      sel=1
    CASE 135
      sel=APP_COUNT
    CASE 136
      sel=MAX(1,sel-ROW_COUNT)
    CASE 137
      sel=MIN(APP_COUNT,sel+ROW_COUNT)
    CASE 13
      IF sel=1 THEN ExitLauncher
      LaunchApp
    CASE 146
      IF sel>1 AND appKind$(sel)<>"basic" THEN EditArgs
    CASE 149
      ' Redraw and recheck file status.
      PAUSE 20
    CASE 27,154
      ExitLauncher
  END SELECT
  IF sel<first THEN first=sel
  IF sel>=first+ROW_COUNT THEN first=sel-ROW_COUNT+1
  first=MIN(first,APP_COUNT-ROW_COUNT+1)
LOOP

SUB DrawMenu
  LOCAL INTEGER j, yy, fg, bg
  LOCAL STRING platform$
  CLS RGB(BLACK)
  BOX 0,0,800,65,0,RGB(BLUE),RGB(BLUE)
  TEXT 20,12,"CMM2 APP LAUNCHER","LT",1,2,RGB(WHITE),RGB(BLUE)
  TEXT 20,42,"MMBasic 8.00 - V0.20   |   G"+STR$(GENERATION),"LT",1,1,RGB(WHITE),RGB(BLUE)
  BOX 12,78,300,465,1,RGB(CYAN)
  BOX 324,78,464,465,1,RGB(CYAN)
  TEXT 25,90,"APPLICATIONS","LT",1,1,RGB(CYAN),RGB(BLACK)
  TEXT 298,90,STR$(sel)+"/"+STR$(APP_COUNT),"RT",1,1,RGB(CYAN),RGB(BLACK)
  FOR j=first TO MIN(APP_COUNT,first+ROW_COUNT-1)
    yy=118+(j-first)*21
    fg=RGB(WHITE): bg=RGB(BLACK)
    IF NOT Compatible(j) THEN fg=RGB(YELLOW)
    IF j=sel THEN bg=RGB(BLUE)
    BOX 18,yy,288,21,0,bg,bg
    TEXT 26,yy+3,appName$(j),"LT",1,1,fg,bg
  NEXT j
  SELECT CASE appGen$(sel)
    CASE "123"
      platform$="G1 / G2 / G3"
    CASE "23"
      platform$="G2 / G3"
    CASE "1"
      platform$="G1"
  END SELECT
  TEXT 340,90,appCat$(sel)+"  |  "+platform$,"LT",1,1,RGB(CYAN),RGB(BLACK)
  TEXT 340,118,appName$(sel),"LT",1,2,RGB(YELLOW),RGB(BLACK)
  InfoBlock 154,"DESCRIPTION",appInfo$(sel),2
  InfoBlock 216,"REQUIREMENTS",appReq$(sel),3
  CheckStatus
  TEXT 340,288,LEFT$(status$,53),"LT",1,1,statusColour,RGB(BLACK)
  InfoBlock 310,"CONTROLS",appKeys$(sel),3
  InfoBlock 382,"EXIT / RETURN",appExit$(sel),2
  IF sel>1 THEN
    TEXT 340,440,appDir$(sel)+appFile$(sel),"LT",1,1,RGB(CYAN),RGB(BLACK)
    IF appKind$(sel)<>"basic" THEN
      TEXT 340,462,"Arguments: "+LEFT$(appArgs$(sel),41),"LT",1,1,RGB(WHITE),RGB(BLACK)
      IF appArgs$(sel)="" THEN TEXT 340,478,"F2: edit arguments","LT",1,1,RGB(WHITE),RGB(BLACK)
      IF LEN(appArgs$(sel))>41 THEN TEXT 340,478,"(more arguments; use F2 to view)","LT",1,1,RGB(WHITE),RGB(BLACK)
    ENDIF
    TEXT 340,514,"ENTER: Start","LT",1,1,RGB(YELLOW),RGB(BLACK)
  ELSE
    TEXT 340,514,"ENTER: Open MMBasic console","LT",1,1,RGB(YELLOW),RGB(BLACK)
  ENDIF
  BOX 0,555,800,45,0,RGB(BLUE),RGB(BLUE)
  TEXT 20,560,"UP/DOWN: Select   PGUP/PGDN: Page   HOME/END: First/Last","LT",1,1,RGB(WHITE),RGB(BLUE)
  TEXT 20,579,"ENTER: Start   F2: Arguments   F5: Refresh   ESC/F10: MMBasic","LT",1,1,RGB(WHITE),RGB(BLUE)
END SUB

SUB InfoBlock yy AS INTEGER, heading AS STRING, body AS STRING, count AS INTEGER
  LOCAL INTEGER j, sep
  LOCAL STRING line$, rest$
  TEXT 340,yy,heading,"LT",1,1,RGB(CYAN),RGB(BLACK)
  rest$=body
  FOR j=1 TO count
    sep=INSTR(rest$,"|")
    IF sep=0 THEN
      line$=rest$
    ELSE
      line$=LEFT$(rest$,sep-1)
    ENDIF
    IF line$<>"" THEN TEXT 340,yy+16+(j-1)*16,line$,"LT",1,1,RGB(WHITE),RGB(BLACK)
    IF sep=0 THEN EXIT FOR
    rest$=MID$(rest$,sep+1)
  NEXT j
END SUB

FUNCTION Compatible(idx AS INTEGER) AS INTEGER
  Compatible=(INSTR(appGen$(idx),STR$(GENERATION))>0)
END FUNCTION

FUNCTION Present(p AS STRING) AS INTEGER
  Present=0
  IF MM.INFO(EXISTS FILE p) THEN Present=(MM.INFO(FILESIZE p)>0)
END FUNCTION

SUB CheckStatus
  LOCAL INTEGER ok
  LOCAL STRING f$
  statusColour=RGB(GREEN)
  status$="Executable found"
  IF sel=1 THEN
    status$="Ready"
    EXIT SUB
  ENDIF
  f$=appFile$(sel)
  IF NOT Compatible(sel) THEN
    status$="Not intended for this CMM2 generation"
    statusColour=RGB(YELLOW)
    EXIT SUB
  ENDIF
  IF NOT Present(appDir$(sel)+f$) THEN
    status$="Executable missing or empty!"
    statusColour=RGB(RED)
    EXIT SUB
  ENDIF
  SELECT CASE f$
    CASE "amiga.app"
      IF Present("A:/amiga/amiga-os-130.rom") THEN
        status$="Kickstart ROM found; check your ADF disks"
      ELSE
        status$="Check Kickstart: amiga-os-130.rom missing"
        statusColour=RGB(YELLOW)
      ENDIF
    CASE "atom.app"
      IF Present("A:/atom/roms/ramrom.rom") THEN
        status$="BASIC/OS ROM found; disc ROM optional"
      ELSE
        status$="Missing roms/ramrom.rom"
        statusColour=RGB(YELLOW)
      ENDIF
    CASE "electron.app"
      ok=Present("A:/electron/os") AND Present("A:/electron/basic.rom")
      IF Present("A:/electron/os_basic.ic2") THEN ok=1
      IF ok THEN
        status$="OS/BASIC ROM file(s) found"
      ELSE
        status$="Missing OS/BASIC ROMs"
        statusColour=RGB(YELLOW)
      ENDIF
    CASE "dragon.app"
      ok=Present("A:/dragon/d64rom1.rom") AND Present("A:/dragon/d64rom2.rom")
      IF ok THEN
        status$="Dragon 64 ROMs found; disc ROM optional"
      ELSEIF Present("A:/dragon/d32.rom") THEN
        status$="Dragon 32 ROM found; use -machine dragon32"
        statusColour=RGB(YELLOW)
      ELSE
        status$="Missing Dragon 32/64 ROMs"
        statusColour=RGB(YELLOW)
      ENDIF
    CASE "hexen.app"
      IF Present("A:/hexen/hexen.wad") THEN
        status$="Hexen WAD found"
      ELSE
        status$="Missing hexen.wad (see ROM Download Manager)"
        statusColour=RGB(YELLOW)
      ENDIF
    CASE "msx.app"
      ok=Present("A:/msx/msx2.rom") AND Present("A:/msx/msx2ext.rom")
      IF Present("A:/msx/msx.rom") THEN ok=1
      IF ok THEN
        status$="MSX BASIC ROMs found; check disk.rom for disks"
      ELSE
        status$="C-BIOS ready; optional BASIC ROMs absent"
        statusColour=RGB(YELLOW)
      ENDIF
    CASE "trs80.app"
      IF Present("A:/trs80/level2.rom") OR Present("A:/trs80/model3.rom") THEN
        status$="Model I/III ROM found"
      ELSEIF Present("A:/trs80/ld4-631.dsk") THEN
        status$="4P boot disk found; Model I/III ROMs absent"
        statusColour=RGB(YELLOW)
      ELSE
        status$="Check ROMs or provide a Model 4P boot disk"
        statusColour=RGB(YELLOW)
      ENDIF
    CASE "atari800.app","ace.app","apple2.app","bbc.app","c64.app","spectrum.app"
      status$="ROMs built in"
    CASE "cpc.app"
      status$="Check supplied ROMs in rom/ folder"
    CASE "pc386.app"
      IF Present("A:/pc386/freedos.img") AND Present("A:/pc386/pc386.ini") THEN
        status$="Default FreeDOS image and config found"
      ELSE
        status$="Default FreeDOS image or config missing"
        statusColour=RGB(YELLOW)
      ENDIF
    CASE "quake.app"
      IF Present("A:/quake/id1/pak0.pak") THEN
        status$="Shareware PAK found"
      ELSE
        status$="Check Quake data: id1/pak0.pak missing"
        statusColour=RGB(YELLOW)
      ENDIF
    CASE "zeptoforth.app","zeptoforth_g1.app"
      IF NOT Present(appDir$(sel)+LEFT$(f$,LEN(f$)-4)+".img") THEN
        status$="Matching Forth image missing"
        statusColour=RGB(YELLOW)
      ENDIF
    CASE "curl.app","browser.app","radio.app","roms.bas"
      status$="Requires configured WiFi"
      statusColour=RGB(YELLOW)
  END SELECT
END SUB

SUB EditArgs
  LOCAL STRING work$, ch$
  LOCAL INTEGER kk
  work$=appArgs$(sel)
  CLS RGB(BLACK)
  TEXT 20,18,"START ARGUMENTS","LT",1,2,RGB(CYAN),RGB(BLACK)
  TEXT 20,65,appName$(sel)
  TEXT 20,90,appDir$(sel)+appFile$(sel)
  TEXT 20,135,"Enter arguments exactly as after the comma of RUN."
  IF appKind$(sel)="compiler" THEN TEXT 20,135,"Enter the C or BASIC source filename for CC.     "
  TEXT 20,165,"Example: "+appExample$(sel)
  TEXT 20,200,"F3: Copy example   BACKSPACE: Delete   F4: Clear"
  TEXT 20,220,"ENTER: Save and return   ESC: Cancel"
  DO
    BOX 20,255,760,40,1,RGB(CYAN),RGB(BLACK)
    TEXT 30,269,RIGHT$(work$,90)+"_","LT",1,1,RGB(WHITE),RGB(BLACK)
    DO
      ch$=INKEY$
      PAUSE 20
    LOOP UNTIL ch$<>""
    kk=ASC(ch$)
    SELECT CASE kk
      CASE 13
        appArgs$(sel)=work$
        EXIT SUB
      CASE 27
        EXIT SUB
      CASE 8,127
        IF LEN(work$)>0 THEN work$=LEFT$(work$,LEN(work$)-1)
      CASE 147
        work$=appExample$(sel)
      CASE 148
        work$=""
      CASE 32 TO 126
        IF LEN(work$)<180 THEN work$=work$+ch$
    END SELECT
  LOOP
END SUB

SUB LaunchApp
  LOCAL STRING f$, command$, q$
  LOCAL INTEGER errCode
  f$=appFile$(sel)
  target$=appDir$(sel)+f$
  IF NOT Compatible(sel) THEN
    ShowMessage "Not supported on selected generation."
    EXIT SUB
  ENDIF
  IF NOT Present(target$) THEN
    ShowMessage "File not found or empty: "+f$
    EXIT SUB
  ENDIF
  IF (appKind$(sel)="required" OR appKind$(sel)="compiler") AND appArgs$(sel)="" THEN
    EditArgs
    EXIT SUB
  ENDIF
  q$=CHR$(34)
  IF appKind$(sel)="compiler" THEN
    IF INSTR(appArgs$(sel),q$)>0 THEN
      ShowMessage "Enter source filename without quotes."
      EXIT SUB
    ENDIF
    command$="CC "+q$+appArgs$(sel)+q$
    CHDIR "A:/"
  ELSE
    CHDIR appDir$(sel)
    command$="RUN "+q$+f$+q$
    IF appArgs$(sel)<>"" THEN command$=command$+", "+appArgs$(sel)
  ENDIF
  CLS
  IF f$="browser.app" THEN MODE 9,16
  ON ERROR CLEAR
  IF appKind$(sel)="compiler" OR appArgs$(sel)<>"" THEN
    ' CMM2 RUN takes raw words after the comma; see Peter's roms.bas.
    ON ERROR SKIP
    EXECUTE command$
  ELSE
    ' Preserve the tested V0.10 no-argument launch path.
    ON ERROR SKIP
    RUN appFile$(sel)
  ENDIF
  errCode=MM.ERRNO
  runError$=MM.ERRMSG$
  ON ERROR CLEAR
  IF errCode<>0 THEN
    PRINT
    PRINT "Error: ";runError$
    WaitForKey
  ELSEIF appKind$(sel)="required" OR appKind$(sel)="compiler" THEN
    WaitForKey
  ENDIF
  CHDIR "A:/"
  MODE 1
  FONT 1
  COLOUR RGB(WHITE),RGB(BLACK)
END SUB

SUB WaitForKey
  LOCAL STRING ch$
  PRINT
  PRINT "Press any key to return to App Launcher."
  DO
    ch$=INKEY$
    PAUSE 20
  LOOP UNTIL ch$<>""
END SUB

SUB ShowMessage msg AS STRING
  TEXT 340,496,LEFT$(msg,53),"LT",1,1,RGB(RED),RGB(BLACK)
  PAUSE 1500
END SUB

SUB ExitLauncher
  CHDIR "A:/"
  COLOUR RGB(WHITE), RGB(BLACK)
  CLS
  END
END SUB

' App name, directory, file, category, supported generations
' Description, requirements
' Controls, exit, example arguments, launch type

DATA "MMBasic Console","A:/","","System","123"
DATA "Native BASIC development environment.","No additional files needed."
DATA "ENTER opens the command prompt.|RUN launcher again to reopen the menu.","ESC or ENTER","","console"

DATA "Acorn Atom","A:/atom/","atom.app","Emulator","123"
DATA "Acorn Atom with BASIC, assembler and AtoMMC.","ramrom.rom in roms/; dosrom.rom for discs."
DATA "F12 / Alt+M: menu|F11 / Pause: BREAK|Alt / Tab: REPT","Ctrl+Alt+End","game.uef","normal"

DATA "Acorn Electron","A:/electron/","electron.app","Emulator","123"
DATA "Acorn Electron with tape, ADFS/DFS and cartridges.","OS and BASIC ROMs (or os_basic.ic2).|Disc and Plus 1 ROMs are optional."
DATA "F12 / Alt+M: menu|F11 / Pause: BREAK|End: COPY","Ctrl+Alt+End","game.uef","normal"

DATA "Amstrad CPC","A:/cpc/","cpc.app","Emulator","123"
DATA "Amstrad CPC 464, 664 or 6128; starts as 6128.","ROMs supplied in rom/; media in disk/."
DATA "F11: media; F12: settings|Ctrl+Alt+Del: reset|Save a snapshot to preserve disk changes.","Ctrl+Alt+End","","normal"

DATA "Apple II","A:/apple2/","apple2.app","Emulator","123"
DATA "Enhanced Apple //e, 128K, two Disk II drives.","ROMs built in; disk images in A:/apple2."
DATA "See App User Guide for keys and disk menu.","See App User Guide; reset if necessary.","","normal"

DATA "Atari 800","A:/atari800/","atari800.app","Emulator","123"
DATA "Atari 400/800, XL/XE and 5200; starts as 800XL.","Altirra ROMs built in; Atari ROMs optional."
DATA "F1: menu; Alt+B: BASIC on/off|F5: reset; F12: turbo|Alt+J: input devices","F9 or Ctrl+Alt+End","","normal"

DATA "BBC Micro","A:/bbc/","bbc.app","Emulator","123"
DATA "BBC Micro Model B and Master 128, at 50 Hz.","ROMs built in; disc images in disk/."
DATA "F11: discs; F12: settings|Pause: BREAK; End: COPY|F1-F10: BBC f0-f9","Ctrl+Alt+End","disk/elite.ssd","normal"

DATA "C Compiler","A:/cc/","cc.app","Programming","123"
DATA "Compile C or MMBasic source to bytecode.","Keep the complete A:/cc folder with headers."
DATA "F2: enter source path (relative to A:/).|ENTER invokes CC, not RUN on the source.","Compilation returns to launcher.","A:/hello.c","compiler"

DATA "Commodore 64","A:/c64/","c64.app","Emulator","123"
DATA "PAL Commodore 64 with 1541 drive, at 50 Hz.","ROMs built in; .prg/.d64/.g64/.d81/.crt."
DATA "F9: swap joysticks; F10: programs/disks|F11: RESTORE; Esc: RUN/STOP|Ctrl+Alt+Del: reset C64","Ctrl+Alt+End","","normal"

DATA "Commodore Amiga","A:/amiga/","amiga.app","Emulator","23"
DATA "PAL Amiga 500 with 1 MB and original chipset.","Own amiga-os-130.rom and ADF disk images.|Use legally obtained ROMs and disks."
DATA "F11: disk menu; F12: exit|Ctrl+Alt+Del: reset Amiga|Mouse / USB gamepad supported","F12 or Ctrl+Alt+End","game.adf","normal"

DATA "CP/M","A:/cpm/","cpm.app","Emulator","123"
DATA "CP/M 2.2 with Z80 emulation and VT100 console.","Included tools and MBASIC in A:/cpm/A/0."
DATA "F12: menu; W: stop hung program|At A0> type DIR or MBASIC.","EXIT at A0> or F12, Q","-term vt52","normal"

DATA "cURL","A:/curl/","curl.app","Network tool","123"
DATA "Transfer data using HTTP/HTTPS and forms.","WiFi configured; cacert.pem and correct clock."
DATA "F2: enter curl options and URL.|Output files use current directory.","Ctrl+C or command completion","-o page.html https://example.com/","required"

DATA "Doom","A:/Doom/","doom.app","Game","123"
DATA "Doom engine with Freedoom Phase 1.","Freedoom WAD included; own Doom WAD optional."
DATA "Arrows: move; Ctrl: fire; Space: use|Shift: run; Alt+arrows: strafe|Esc: menu","Ctrl+C","-iwad doom.wad","normal"

DATA "Dragon","A:/dragon/","dragon.app","Emulator","123"
DATA "Dragon 32/64 with tapes, discs and cartridges.","Dragon ROMs required; ddos10.rom for discs."
DATA "F1 / Alt+M: menu|Esc: BREAK|Starts as Dragon 64.","Ctrl+Alt+End","-machine dragon32","normal"

DATA "GZIP","A:/zip/","gzip.app","Archive tool","123"
DATA "Compress or decompress .gz files.","Choose input/output files with options."
DATA "F2: enter arguments; -h shows options.|Use absolute paths to files outside zip/.","Ctrl+C or command completion","-h","required"

DATA "Heretic","A:/heretic/","heretic.app","Game","123"
DATA "Heretic engine with shareware episode 1.","HERETIC1.WAD included; full WAD optional."
DATA "Arrows: move; Ctrl: fire; Space: use|Shift: run; Alt+arrows: strafe|[ / ]: choose item; Enter: use","Ctrl+C","","normal"

DATA "Hexen","A:/hexen/","hexen.app","Game","123"
DATA "Hexen: Beyond Heretic engine.","Requires hexen.wad (full game or demo).|ROM Manager can fetch the demo WAD."
DATA "Arrows: move; Ctrl: fire; Space: use|/ : jump; Backspace: use artifacts|[ / ]: select artifact; Enter: use","Ctrl+C","-file hexdd.wad","normal"

DATA "Jupiter Ace","A:/ace/","ace.app","Emulator","123"
DATA "1982 Z80 home computer with Forth, not BASIC.","ROM built in; tapes/ and snaps/ for files."
DATA "Alt+M: menu; Esc: BREAK|Try 2 2 + . then Enter (prints 4).|VLIST lists Forth words.","Ctrl+Alt+End","","normal"

DATA "Maximite Orchestra","A:/orchestra/","orchestra.app","Music","123"
DATA "Virtual band with chords, styles and instruments.","USB mouse or touch screen; 1024x600 monitor.|Instrument folder for your CMM2 generation."
DATA "Song > Demo: demonstration|Play: start band; choose chords and style|Touch/click/key: stop demo","Quit button","-demo","normal"

DATA "MicroPython","A:/","micropython.app","Programming","123"
DATA "MicroPython with graphics, audio, GPIO and more.","SD card at /; USB at /usb. WiFi optional."
DATA "Ctrl+C: interrupt Python program.|Use the Python interactive prompt.","machine.reset() (may reset CMM2)","","normal"

DATA "MSX","A:/msx/","msx.app","Emulator","123"
DATA "MSX and MSX2 with cartridge and disk support.","C-BIOS built in for cartridges.|MSX BASIC needs extra ROMs; disk.rom for disks."
DATA "F12: menu; F11: arrow-key joystick|End: STOP; Page Up: SELECT|Left Alt: GRAPH","Ctrl+Alt+End","game.rom","normal"

DATA "Nintendo NES","A:/nes/","nes.app","Emulator","123"
DATA "NES emulator using QuickNES, with free games.","Cartridges (.nes) in A:/nes; USB pad optional."
DATA "Arrows/WASD: move; X: A; Z: B|Enter: START; Space: SELECT|F12: menu; F11: cartridges","Ctrl+Alt+End or Ctrl+C","","normal"

DATA "PC 386","A:/pc386/","pc386.app","Emulator","123"
DATA "386 PC with VGA and sound; boots FreeDOS 1.3.","pc386.ini and freedos.img included."
DATA "Ctrl+Alt+PgUp/PgDn: swap drive A disk|Own DOS or Windows disks can be installed.","Ctrl+Alt+End","msdos.ini","normal"

DATA "Quake","A:/quake/","quake.app","Game","23"
DATA "Quake with shareware episode 1.06.","Shareware data in ID1/PAK0.PAK."
DATA "Arrows: move; Ctrl: fire; Space: jump|Shift: run; Esc: menu|Key left of 1: console","F10 then Y, or Ctrl+C","","normal"

DATA "Radio","A:/radio/","radio.app","Network / audio","23"
DATA "Internet radio and podcast player.","WiFi configured; cacert.pem for HTTPS."
DATA "Keyboard or USB touchscreen (RC2+)|B: go back in supported streams|See App User Guide for other keys.","See App User Guide; reset if necessary.","","normal"

DATA "ROM Download Manager","A:/","roms.bas","Setup tool","123"
DATA "Original ROM download manager by Peter Mather.","WiFi configured; curl, unzip and tar needed.|Only download ROMs you may legally use."
DATA "Select the desired ROM set in its own menu.|Q: quit. RUN launcher again afterwards.","Q returns to MMBasic","","basic"

DATA "SC-IM","A:/scim/","scim.app","Application","123"
DATA "Keyboard-driven spreadsheet with formulas.","Native .sc format; CSV import/export."
DATA "= : enter number/formula; < : text|:w saves; :help opens help|Alt+= / Alt+-: mode and font","Type :q","budget.sc","normal"

DATA "ScummVM","A:/quest/","scummvm.app","Game","123"
DATA "Interpreter for classic adventure games.","Three free games supplied; own data supported."
DATA "Arrows/Enter: choose a game|Ctrl+Alt+Del: return to list|F5: save/restore menu in LucasArts games","Ctrl+C","dott","normal"

DATA "SQL","A:/sql/","sql.app","Database tool","123"
DATA "SQLite command-line queries against databases.","Sample computers.db; SQL module for BASIC."
DATA "F2: database filename and SQL statement.|-h includes column headings.","Command completion","","required"

DATA "TAR","A:/zip/","tar.app","Archive tool","123"
DATA "Read or create .tar and .tar.gz archives.","Choose archive and destination with options."
DATA "F2: enter arguments; -h shows options.|Use absolute paths to files outside zip/.","Ctrl+C or command completion","-h","required"

DATA "TRS-80","A:/trs80/","trs80.app","Emulator","123"
DATA "TRS-80 Models I, III, 4 and 4P.","Model I/III need ROMs; 4P boot ROM built in.|4P requires a bootable system disk."
DATA "F7: menu; F10: reset|Shift+F10: power-on reset; Esc: BREAK|Home: CLEAR","F8 or Ctrl+Alt+End","-model 4p -disk0 ld4-631.dsk","normal"

DATA "UNZIP","A:/zip/","unzip.app","Archive tool","123"
DATA "Extract files from .zip archives.","Choose archive and extraction directory."
DATA "F2: enter arguments; -h shows options.|Use absolute paths to files outside zip/.","Ctrl+C or command completion","-h","required"

DATA "VT100","A:/vt100/","vt100.app","Terminal","123"
DATA "VT100 terminal for a PicoMite or other computer.","COM1/2 or USB serial COM4-7."
DATA "F2: set COM port and baud rate.|Shift+F12 / Pause: setup, XMODEM, Quit|Ctrl+C is sent to the remote computer.","Setup menu > Quit","COM4 115200","required"

DATA "Web Browser","A:/browser/","browser.app","Network tool","23"
DATA "NetSurf web browser; links and images, no JS.","WiFi configured; 16-bit colour mode required."
DATA "Mouse: follow links; F2: optional URL|Launcher sets MODE 9,16 before RUN.","Ctrl+C or close button","https://mather.host/","normal"

DATA "WordGrinder","A:/wordgrinder/","wordgrinder.app","Application","123"
DATA "Word processor with export to ODT/HTML/Markdown.","No mouse; spell checking on G2/G3."
DATA "Esc: menu; Ctrl+S: save|Alt+= / Alt+-: mode and font|F2 can name a document to open.","Ctrl+Q","letter.wg","normal"

DATA "zeptoforth","A:/zeptoforth/","zeptoforth.app","Programming","23"
DATA "Forth 1.17.2.1 with tasks and zeptoed editor.","Keep zeptoforth.img with its application."
DATA "Type WORDS to list available words.|Ctrl+C stops a running word.","Type bye","","normal"

DATA "zeptoforth G1","A:/zeptoforth/","zeptoforth_g1.app","Programming","1"
DATA "Forth variant for original CMM2 (Generation 1).","Keep zeptoforth_g1.img with its application."
DATA "Type WORDS to list available words.|Ctrl+C stops a running word.","Type bye","","normal"

DATA "ZIP","A:/zip/","zip.app","Archive tool","123"
DATA "Create .zip archives.","Choose archive and input files with options."
DATA "F2: enter arguments; -h shows options.|Use absolute paths to files outside zip/.","Ctrl+C or command completion","-h","required"

DATA "ZX Spectrum","A:/spectrum/","spectrum.app","Emulator","123"
DATA "ZX Spectrum 48K/128K, at 50 Hz.","ROMs built in; tapes and snapshots in folder."
DATA "F1: menu; F5: open file; F6: tape|F3/F4: load/save snapshot; F11: reset|F9/F10: volume; F12: restart emulator","Ctrl+Alt+End","","normal"
