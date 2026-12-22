' MMBasic App Launcher V0.33 - PicoMite HDMI/USB firmware support
' CMM2 (G1/G2/G3), PicoMitePC3, PicoMiteHDMIUSB and PicoMiteHDMIUSBWEB.
' PicoMite variants require working PSRAM and MMBasic 8.
' Based on CMM2 App Launcher V0.20 by ManiB.
' Catalogues: CMM2 Programs 8.00.00RC5 / PicoMite Programs 8.00.00RC7.
' Install as AppLauncher.bas in the SD card root. No OPTION is changed.
' GENERATION is used only on the CMM2. PLATFORM_OVERRIDE: 0=auto,1=CMM2,2=PicoMite.

OPTION EXPLICIT
CONST GENERATION = 2
CONST PLATFORM_OVERRIDE = 0
CONST APP_MAX = 39
CONST COL_NAME = 1
CONST COL_DIR = 2
CONST COL_FILE = 3
CONST COL_CAT = 4
CONST COL_GEN = 5
CONST COL_INFO = 6
CONST COL_REQ = 7
CONST COL_KEYS = 8
CONST COL_EXIT = 9
CONST COL_EXAMPLE = 10
CONST COL_KIND = 11
CONST COL_ARGS = 12

DIM INTEGER sel=1, first=1, i, k, appCount, rowCount, platform
DIM STRING key$, target$, status$, runError$, machine$, sdRoot$, boardName$
DIM INTEGER statusColour, screenW, screenH, fontW, fontH, lineH
DIM INTEGER panelY, panelBottom, footerY, listW, listY, rowH
DIM INTEGER infoX, infoCols, listCols, infoWidth
DIM INTEGER lastClockTick, picoWiFi

machine$=UCASE$(MM.DEVICE$)
platform=PLATFORM_OVERRIDE
IF platform=0 THEN
  IF INSTR(machine$,"COLOUR MAXIMITE 2") THEN platform=1
  IF INSTR(machine$,"PICOMITEPC3") OR INSTR(machine$,"PICOMITEHDMIUSB") THEN platform=2
ENDIF
SELECT CASE platform
  CASE 1
    sdRoot$="A:/"
    boardName$="CMM2 G"+STR$(GENERATION)
    appCount=39
    RESTORE CmmApps
  CASE 2
    sdRoot$="B:/"
    boardName$="Pico Computer 3"
    picoWiFi=1
    IF INSTR(machine$,"PICOMITEHDMIUSB") THEN
      boardName$="PicoMite HDMI/USB"
      picoWiFi=0
      IF INSTR(machine$,"WEB") THEN
        boardName$="PicoMite HDMI/USB WEB"
        picoWiFi=1
      ENDIF
    ENDIF
    IF MM.INFO(PSRAM SIZE)=0 THEN
      PRINT "PicoMite apps require enabled PSRAM."
      PRINT "Check the PSRAM chip and OPTION PSRAM PIN."
      END
    ENDIF
    appCount=30
    RESTORE PicoApps
  CASE ELSE
    PRINT "Unsupported platform: ";MM.DEVICE$
    PRINT "This version targets CMM2, PC3 and PicoMite HDMI/USB with PSRAM."
    END
END SELECT

' One contiguous large array: PicoMite allocates arrays >52 KB in PSRAM.
' Do NOT split this into small arrays or shorten the element LENGTH.
DIM STRING appData$(APP_MAX,12)

ChangeFolder sdRoot$
InitDisplay

FOR i=1 TO appCount
  READ appData$(i,COL_NAME),appData$(i,COL_DIR),appData$(i,COL_FILE),appData$(i,COL_CAT),appData$(i,COL_GEN)
  READ appData$(i,COL_INFO),appData$(i,COL_REQ)
  READ appData$(i,COL_KEYS),appData$(i,COL_EXIT),appData$(i,COL_EXAMPLE),appData$(i,COL_KIND)
  IF platform=1 AND appData$(i,COL_FILE)="sql.app" THEN
    appData$(i,COL_EXAMPLE)="computers.db "+CHR$(34)+"SELECT name FROM computer"+CHR$(34)
  ENDIF
NEXT i

DO
  IF sel<first THEN first=sel
  IF sel>=first+rowCount THEN first=sel-rowCount+1
  first=MAX(1,MIN(first,appCount-rowCount+1))
  DrawMenu
  DO
    key$=INKEY$
    IF TIMER-lastClockTick>=250 THEN DrawClock
    PAUSE 20
  LOOP UNTIL key$<>""
  k=ASC(key$)
  SELECT CASE k
    CASE 128
      IF sel=1 THEN
        sel=appCount
      ELSE
        sel=sel-1
      ENDIF
    CASE 129
      IF sel=appCount THEN
        sel=1
      ELSE
        sel=sel+1
      ENDIF
    CASE 134
      sel=1
    CASE 135
      sel=appCount
    CASE 136
      sel=MAX(1,sel-rowCount)
    CASE 137
      sel=MIN(appCount,sel+rowCount)
    CASE 13
      IF sel=1 THEN ExitLauncher
      IF platform=2 AND appData$(sel,COL_FILE)="cpm.app" AND appData$(sel,COL_ARGS)="" THEN
        IF Present("B:/cpm/cpm.app") THEN EXIT DO
      ENDIF
      LaunchApp
    CASE 145
      FullInfo
    CASE 146
      IF sel>1 AND appData$(sel,COL_KIND)<>"basic" THEN EditArgs
    CASE 149
      ' Refresh redraws and rechecks file status on the next loop.
      PAUSE 20
    CASE 150
      ShowMemory
    CASE 27,154
      ExitLauncher
  END SELECT
LOOP

' Only reached for the PC3 CP/M cold launch with no arguments.
' CP/M needs one contiguous SRAM heap block of 89 KB.
' Clearing the launcher variables may make that block available.
' After CP/M ends, restart the launcher; its menu and args reset.
ChangeFolder "B:/cpm/"
MODE 1
CLS
CLEAR
ON ERROR SKIP
RUN "B:/cpm/cpm.app"
IF MM.ERRNO<>0 THEN PRINT "Error: ";MM.ERRMSG$
ON ERROR CLEAR
PRINT
PRINT "Press any key to restart App Launcher."
DO
  PAUSE 20
LOOP UNTIL INKEY$<>""
RUN

SUB ChangeFolder folder$
  IF platform=2 THEN
    ' DRIVE is a PicoMite command, execute it only on that platform.
    EXECUTE "DRIVE "+CHR$(34)+"B:"+CHR$(34)
    CHDIR MID$(folder$,3)
  ELSE
    CHDIR folder$
  ENDIF
END SUB

SUB InitDisplay
  IF platform=2 THEN
    MODE 3
  ELSE
    MODE 1
  ENDIF
  FONT 1
  COLOUR RGB(WHITE),RGB(BLACK)
  screenW=MM.HRES : screenH=MM.VRES
  fontW=MM.FONTWIDTH : fontH=MM.FONTHEIGHT
  IF screenW<640 OR screenH<480 THEN
    CLS
    PRINT "Launcher needs a display of at least 640x480."
    PRINT "Set the HDMI resolution before restarting the launcher."
    END
  ENDIF
  lineH=fontH+2+MAX(0,(screenH-480)\24)
  footerY=screenH-(fontH*3+8)
  panelY=fontH*4+10
  panelBottom=footerY-8
  listW=INT(screenW*0.375)
  listY=panelY+fontH+12
  rowH=MAX(fontH+5,screenH\29)
  rowCount=MAX(1,(panelBottom-listY-4)\rowH)
  listCols=(listW-26)\fontW
  infoX=listW+32
  infoWidth=screenW-infoX-22
  infoCols=infoWidth\fontW
END SUB

SUB DrawMenu
  LOCAL INTEGER j, yy, fg, bg, n, titleScale, detailY
  LOCAL STRING platform_name$, label$
  CLS RGB(BLACK)
  BOX 0,0,screenW,panelY-8,0,RGB(BLUE),RGB(BLUE)
  TEXT 16,6,"MMBASIC APP LAUNCHER","LT",1,2,RGB(WHITE),RGB(BLUE)
  TEXT 16,2*fontH+12,"MMBasic 8.00 - V0.33   |   "+boardName$,"LT",1,1,RGB(WHITE),RGB(BLUE)
  DrawClock
  BOX 8,panelY,listW,panelBottom-panelY,1,RGB(CYAN)
  BOX listW+16,panelY,screenW-listW-24,panelBottom-panelY,1,RGB(CYAN)
  TEXT 16,panelY+6,"APPLICATIONS","LT",1,1,RGB(CYAN),RGB(BLACK)
  TEXT listW,panelY+6,STR$(sel)+"/"+STR$(appCount),"RT",1,1,RGB(CYAN),RGB(BLACK)
  FOR j=first TO MIN(appCount,first+rowCount-1)
    yy=listY+(j-first)*rowH
    fg=RGB(WHITE): bg=RGB(BLACK)
    IF NOT Compatible(j) THEN fg=RGB(YELLOW)
    IF j=sel THEN bg=RGB(BLUE)
    BOX 12,yy,listW-8,rowH,0,bg,bg
    TEXT 18,yy+(rowH-fontH)\2,LEFT$(appData$(j,COL_NAME),listCols),"LT",1,1,fg,bg
  NEXT j
  platform_name$=boardName$
  IF platform=1 THEN
    SELECT CASE appData$(sel,COL_GEN)
      CASE "123"
        platform_name$="G1 / G2 / G3"
      CASE "23"
        platform_name$="G2 / G3"
      CASE "1"
        platform_name$="G1"
    END SELECT
  ENDIF
  TEXT infoX,panelY+6,LEFT$(appData$(sel,COL_CAT)+"  |  "+platform_name$,infoCols),"LT",1,1,RGB(CYAN),RGB(BLACK)
  titleScale=1
  IF LEN(appData$(sel,COL_NAME))*fontW*2<=infoWidth THEN titleScale=2
  TEXT infoX,panelY+fontH+12,LEFT$(appData$(sel,COL_NAME),infoCols),"LT",1,titleScale,RGB(YELLOW),RGB(BLACK)
  detailY=panelY+fontH*3+18
  InfoBlock detailY,"DESCRIPTION",appData$(sel,COL_INFO),2
  detailY=detailY+3*lineH+2
  InfoBlock detailY,"REQUIREMENTS",appData$(sel,COL_REQ),3
  detailY=detailY+4*lineH+2
  CheckStatus
  DrawLines infoX,detailY,status$,infoCols,2,lineH,statusColour
  detailY=detailY+2*lineH+2
  InfoBlock detailY,"CONTROLS",appData$(sel,COL_KEYS),4
  detailY=detailY+5*lineH+2
  InfoBlock detailY,"EXIT / RETURN",appData$(sel,COL_EXIT),2
  IF sel>1 THEN
    TEXT infoX,panelBottom-3*lineH-6,LEFT$(appData$(sel,COL_DIR)+appData$(sel,COL_FILE),infoCols),"LT",1,1,RGB(CYAN),RGB(BLACK)
    IF appData$(sel,COL_KIND)<>"basic" THEN
      label$="Arguments: "+appData$(sel,COL_ARGS)
      IF appData$(sel,COL_ARGS)="" THEN label$="F2: edit start arguments"
      TEXT infoX,panelBottom-2*lineH-6,LEFT$(label$,infoCols),"LT",1,1,RGB(WHITE),RGB(BLACK)
    ENDIF
    TEXT infoX,panelBottom-lineH-6,"ENTER: Start   F1: Full info","LT",1,1,RGB(YELLOW),RGB(BLACK)
  ELSE
    TEXT infoX,panelBottom-lineH-6,"ENTER: Open MMBasic console","LT",1,1,RGB(YELLOW),RGB(BLACK)
  ENDIF
  BOX 0,footerY,screenW,screenH-footerY,0,RGB(BLUE),RGB(BLUE)
  TEXT 12,footerY+4,"UP/DOWN: Select   PGUP/PGDN: Page   HOME/END: First/Last","LT",1,1,RGB(WHITE),RGB(BLUE)
  TEXT 12,footerY+fontH+8,"ENTER: Start  F1: Info  F2: Args  F5: Refresh  F6: Mem  ESC/F10: BASIC","LT",1,1,RGB(WHITE),RGB(BLUE)
END SUB

SUB DrawClock
  ' Right-aligned date and time; refresh only this area, including while idle.
  TEXT screenW-16,9,DATE$,"RT",1,1,RGB(WHITE),RGB(BLUE)
  TEXT screenW-16,9+fontH+2,TIME$,"RT",1,1,RGB(WHITE),RGB(BLUE)
  lastClockTick=TIMER
END SUB

SUB InfoBlock yy AS INTEGER, heading AS STRING, body AS STRING, count AS INTEGER
  TEXT infoX,yy,heading,"LT",1,1,RGB(CYAN),RGB(BLACK)
  DrawLines infoX,yy+lineH,body,infoCols,count,lineH,RGB(WHITE)
END SUB

' Wrap at spaces and honour | as a forced line break.
SUB DrawLines xx AS INTEGER, yy AS INTEGER, body AS STRING, cols AS INTEGER, count AS INTEGER, dy AS INTEGER, fg AS INTEGER
  LOCAL INTEGER j, cut, sep, partLen, take, z
  LOCAL STRING rest$, line$
  rest$=body
  FOR j=1 TO count
    IF rest$="" THEN EXIT FOR
    sep=INSTR(rest$,"|")
    IF sep=0 THEN
      partLen=LEN(rest$)
    ELSE
      partLen=sep-1
    ENDIF
    IF partLen<=cols THEN
      line$=LEFT$(rest$,partLen)
      IF sep=0 THEN
        rest$=""
      ELSE
        rest$=MID$(rest$,sep+1)
      ENDIF
    ELSE
      take=cols
      FOR z=cols TO 2 STEP -1
        IF MID$(rest$,z,1)=" " THEN
          take=z-1
          EXIT FOR
        ENDIF
      NEXT z
      line$=LEFT$(rest$,take)
      rest$=MID$(rest$,take+1)
      DO WHILE LEFT$(rest$,1)=" "
        rest$=MID$(rest$,2)
      LOOP
    ENDIF
    IF j=count AND rest$<>"" THEN line$=LEFT$(line$,cols-3)+"..."
    TEXT xx,yy+(j-1)*dy,line$,"LT",1,1,fg,RGB(BLACK)
  NEXT j
END SUB

SUB FullInfo
  LOCAL INTEGER yy, cols
  LOCAL STRING ch$
  CLS RGB(BLACK)
  cols=(screenW-32)\fontW
  TEXT 16,10,appData$(sel,COL_NAME),"LT",1,1,RGB(YELLOW),RGB(BLACK)
  TEXT 16,10+lineH,appData$(sel,COL_DIR)+appData$(sel,COL_FILE),"LT",1,1,RGB(CYAN),RGB(BLACK)
  yy=10+3*lineH
  TEXT 16,yy,"DESCRIPTION","LT",1,1,RGB(CYAN),RGB(BLACK)
  DrawLines 16,yy+fontH,appData$(sel,COL_INFO),cols,2,fontH,RGB(WHITE)
  yy=yy+3*fontH+4
  TEXT 16,yy,"REQUIREMENTS","LT",1,1,RGB(CYAN),RGB(BLACK)
  DrawLines 16,yy+fontH,appData$(sel,COL_REQ),cols,4,fontH,RGB(WHITE)
  yy=yy+5*fontH+4
  TEXT 16,yy,"CONTROLS","LT",1,1,RGB(CYAN),RGB(BLACK)
  DrawLines 16,yy+fontH,appData$(sel,COL_KEYS),cols,5,fontH,RGB(WHITE)
  yy=yy+6*fontH+4
  TEXT 16,yy,"EXIT / RETURN","LT",1,1,RGB(CYAN),RGB(BLACK)
  DrawLines 16,yy+fontH,appData$(sel,COL_EXIT),cols,3,fontH,RGB(WHITE)
  yy=yy+4*fontH+4
  CheckStatus
  DrawLines 16,yy,status$,cols,2,fontH,statusColour
  TEXT 16,screenH-fontH-12,"Press any key to return","LT",1,1,RGB(YELLOW),RGB(BLACK)
  DO
    ch$=INKEY$
    PAUSE 20
  LOOP UNTIL ch$<>""
END SUB

FUNCTION Compatible(idx AS INTEGER) AS INTEGER
  IF platform=2 THEN
    Compatible=(appData$(idx,COL_GEN)="P")
    IF picoWiFi=0 THEN
      IF appData$(idx,COL_FILE)="curl.app" OR appData$(idx,COL_FILE)="radio.app" OR appData$(idx,COL_FILE)="roms.bas" THEN Compatible=0
    ENDIF
  ELSE
    Compatible=(INSTR(appData$(idx,COL_GEN),STR$(GENERATION))>0)
  ENDIF
END FUNCTION

FUNCTION Present(p AS STRING) AS INTEGER
  Present=0
  IF MM.INFO(EXISTS FILE p)=1 THEN Present=(MM.INFO(FILESIZE p)>0)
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
  f$=appData$(sel,COL_FILE)
  IF NOT Compatible(sel) THEN
    status$="Not intended for this CMM2 generation"
    IF platform=2 THEN status$="Requires WiFi-capable PicoMite firmware"
    statusColour=RGB(YELLOW)
    EXIT SUB
  ENDIF
  IF NOT Present(appData$(sel,COL_DIR)+f$) THEN
    status$="Executable missing or empty!"
    statusColour=RGB(RED)
    EXIT SUB
  ENDIF
  IF platform=2 AND (screenW<>640 OR screenH<>480) AND f$<>"bbc.app" THEN
    status$="Use 640x480 for most PicoMite apps"
    statusColour=RGB(YELLOW)
    EXIT SUB
  ENDIF
  SELECT CASE f$
    CASE "amiga.app"
      IF Present(sdRoot$+"amiga/amiga-os-130.rom") THEN
        status$="Kickstart ROM found; check your ADF disks"
      ELSE
        status$="Check Kickstart: amiga-os-130.rom missing"
        statusColour=RGB(YELLOW)
      ENDIF
    CASE "atom.app"
      IF Present(sdRoot$+"atom/roms/ramrom.rom") THEN
        status$="BASIC/OS ROM found; disc ROM optional"
      ELSE
        status$="Missing roms/ramrom.rom"
        statusColour=RGB(YELLOW)
      ENDIF
    CASE "electron.app"
      ok=Present(sdRoot$+"electron/os") AND Present(sdRoot$+"electron/basic.rom")
      IF Present(sdRoot$+"electron/os_basic.ic2") THEN ok=1
      IF ok THEN
        status$="OS/BASIC ROM file(s) found"
      ELSE
        status$="Missing OS/BASIC ROMs"
        statusColour=RGB(YELLOW)
      ENDIF
    CASE "dragon.app"
      ok=Present(sdRoot$+"dragon/d64rom1.rom") AND Present(sdRoot$+"dragon/d64rom2.rom")
      IF ok THEN
        status$="Dragon 64 ROMs found; disc ROM optional"
      ELSEIF Present(sdRoot$+"dragon/d32.rom") THEN
        status$="Dragon 32 ROM found; use -machine dragon32"
        statusColour=RGB(YELLOW)
      ELSE
        status$="Missing Dragon 32/64 ROMs"
        statusColour=RGB(YELLOW)
      ENDIF
    CASE "hexen.app"
      IF Present(sdRoot$+"hexen/hexen.wad") THEN
        status$="Hexen WAD found"
      ELSE
        status$="Missing hexen.wad (see ROM Download Manager)"
        statusColour=RGB(YELLOW)
      ENDIF
    CASE "msx.app"
      ok=Present(sdRoot$+"msx/msx2.rom") AND Present(sdRoot$+"msx/msx2ext.rom")
      IF Present(sdRoot$+"msx/msx.rom") THEN ok=1
      IF ok THEN
        status$="MSX BASIC ROMs found; check disk.rom for disks"
      ELSE
        status$="C-BIOS ready; optional BASIC ROMs absent"
        statusColour=RGB(YELLOW)
      ENDIF
    CASE "trs80.app"
      IF Present(sdRoot$+"trs80/level2.rom") OR Present(sdRoot$+"trs80/model3.rom") THEN
        status$="Model I/III ROM found"
      ELSEIF Present(sdRoot$+"trs80/ld4-631.dsk") THEN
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
      IF Present(sdRoot$+"pc386/freedos.img") AND Present(sdRoot$+"pc386/pc386.ini") THEN
        status$="Default FreeDOS image and config found"
      ELSE
        status$="Default FreeDOS image or config missing"
        statusColour=RGB(YELLOW)
      ENDIF
    CASE "quake.app"
      IF Present(sdRoot$+"quake/id1/pak0.pak") THEN
        status$="Shareware PAK found"
      ELSE
        status$="Check Quake data: id1/pak0.pak missing"
        statusColour=RGB(YELLOW)
      ENDIF
    CASE "zeptoforth.app","zeptoforth_g1.app"
      IF NOT Present(appData$(sel,COL_DIR)+LEFT$(f$,LEN(f$)-4)+".img") THEN
        status$="Matching Forth image missing"
        statusColour=RGB(YELLOW)
      ENDIF
    CASE "nn_digits.bas","nn_xor.bas"
      IF NOT Present(sdRoot$+"nn/nn.mod") THEN
        status$="Missing nn.mod"
        statusColour=RGB(YELLOW)
      ENDIF
    CASE "computers.bas"
      IF NOT Present(sdRoot$+"sql/sql.mod") OR NOT Present(sdRoot$+"sql/computers.db") THEN
        status$="SQL module or sample database missing"
        statusColour=RGB(YELLOW)
      ENDIF
    CASE "curl.app","browser.app","radio.app","roms.bas"
      status$="Requires configured WiFi"
      statusColour=RGB(YELLOW)
  END SELECT
END SUB

SUB EditArgs
  LOCAL STRING work$, ch$, hint$
  LOCAL INTEGER kk, cols, fieldY
  work$=appData$(sel,COL_ARGS)
  cols=(screenW-40)\fontW
  fieldY=fontH*16+35
  CLS RGB(BLACK)
  TEXT 16,12,"START ARGUMENTS","LT",1,2,RGB(CYAN),RGB(BLACK)
  TEXT 16,48,appData$(sel,COL_NAME)
  TEXT 16,48+lineH,appData$(sel,COL_DIR)+appData$(sel,COL_FILE)
  hint$="Enter arguments as after the comma of RUN."
  IF platform=2 THEN hint$="Enter the argument string without outer quotes."
  IF appData$(sel,COL_KIND)="compiler" THEN hint$="Enter the C or BASIC source filename for CC."
  DrawLines 16,48+3*lineH,hint$,cols,2,lineH,RGB(WHITE)
  DrawLines 16,48+6*lineH,"Example: "+appData$(sel,COL_EXAMPLE),cols,2,lineH,RGB(CYAN)
  TEXT 16,48+9*lineH,"F3: Copy example   BACKSPACE: Delete   F4: Clear"
  TEXT 16,48+10*lineH,"ENTER: Save and return   ESC: Cancel"
  fieldY=MAX(fieldY,48+12*lineH)
  DO
    BOX 16,fieldY,screenW-32,fontH*3,1,RGB(CYAN),RGB(BLACK)
    TEXT 24,fieldY+fontH,RIGHT$(work$,cols-2)+"_","LT",1,1,RGB(WHITE),RGB(BLACK)
    DO
      ch$=INKEY$
      PAUSE 20
    LOOP UNTIL ch$<>""
    kk=ASC(ch$)
    SELECT CASE kk
      CASE 13
        appData$(sel,COL_ARGS)=work$
        EXIT SUB
      CASE 27
        EXIT SUB
      CASE 8,127
        IF LEN(work$)>0 THEN work$=LEFT$(work$,LEN(work$)-1)
      CASE 147
        work$=appData$(sel,COL_EXAMPLE)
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
  f$=appData$(sel,COL_FILE)
  target$=appData$(sel,COL_DIR)+f$
  IF NOT Compatible(sel) THEN
    ShowMessage "Not supported on selected hardware."
    EXIT SUB
  ENDIF
  IF NOT Present(target$) THEN
    ShowMessage "File not found or empty: "+f$
    EXIT SUB
  ENDIF
  IF (appData$(sel,COL_KIND)="required" OR appData$(sel,COL_KIND)="compiler") AND appData$(sel,COL_ARGS)="" THEN
    EditArgs
    EXIT SUB
  ENDIF
  q$=CHR$(34)
  IF appData$(sel,COL_KIND)="compiler" THEN
    IF INSTR(appData$(sel,COL_ARGS),q$)>0 THEN
      ShowMessage "Enter source filename without quotes."
      EXIT SUB
    ENDIF
    command$="CC "+q$+appData$(sel,COL_ARGS)+q$
    ChangeFolder sdRoot$
  ELSE
    ChangeFolder appData$(sel,COL_DIR)
    command$="RUN "+q$+f$+q$
    IF appData$(sel,COL_ARGS)<>"" THEN command$=command$+", "+appData$(sel,COL_ARGS)
  ENDIF
  IF platform=2 AND appData$(sel,COL_KIND)<>"basic" THEN MODE 1
  CLS
  IF platform=1 AND f$="browser.app" THEN MODE 9,16
  ON ERROR CLEAR
  IF platform=2 THEN
    ' PicoMite expects one BASIC string expression after RUN's comma.
    IF appData$(sel,COL_ARGS)<>"" THEN
      ON ERROR SKIP
      RUN appData$(sel,COL_FILE),appData$(sel,COL_ARGS)
    ELSE
      ON ERROR SKIP
      RUN appData$(sel,COL_FILE)
    ENDIF
  ELSE
    ' CMM2 accepts raw command-line words; preserve the V0.20 path.
    IF appData$(sel,COL_KIND)="compiler" OR appData$(sel,COL_ARGS)<>"" THEN
      ON ERROR SKIP
      EXECUTE command$
    ELSE
      ON ERROR SKIP
      RUN appData$(sel,COL_FILE)
    ENDIF
  ENDIF
  errCode=MM.ERRNO
  runError$=MM.ERRMSG$
  ON ERROR CLEAR
  IF errCode<>0 THEN
    PRINT
    PRINT "Error: ";runError$
    WaitForKey
  ELSEIF appData$(sel,COL_KIND)="required" OR appData$(sel,COL_KIND)="compiler" THEN
    WaitForKey
  ENDIF
  ChangeFolder sdRoot$
  InitDisplay
END SUB

SUB ShowMemory
  CLS
  PRINT "Memory usage while launcher is running:"
  PRINT
  ON ERROR SKIP
  MEMORY
  IF MM.ERRNO<>0 THEN PRINT "MEMORY is unavailable in this program."
  ON ERROR CLEAR
  WaitForKey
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
  BOX infoX,panelBottom-lineH-6,infoWidth,lineH,0,RGB(BLACK),RGB(BLACK)
  TEXT infoX,panelBottom-lineH-6,LEFT$(msg,infoCols),"LT",1,1,RGB(RED),RGB(BLACK)
  PAUSE 1500
END SUB

SUB ExitLauncher
  ChangeFolder sdRoot$
  COLOUR RGB(WHITE),RGB(BLACK)
  CLS
  END
END SUB

' App name, directory, file, category, platform/generations
' Description, requirements
' Controls, exit, example arguments, launch type

CmmApps:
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

PicoApps:
DATA "MMBasic Console","B:/","","System","P"
DATA "Native BASIC development environment.","No additional files needed."
DATA "ENTER opens the command prompt.|RUN launcher again to reopen the menu.","ESC or ENTER","","console"

DATA "Acorn Atom","B:/atom/","atom.app","Emulator","P"
DATA "Acorn Atom with BASIC, assembler and AtoMMC.","ramrom.rom in roms/; dosrom.rom for discs."
DATA "F12 / Alt+M: menu|F11 / Pause: BREAK|Alt / Tab: REPT","Ctrl+Alt+End","game.uef","normal"

DATA "Acorn Electron","B:/electron/","electron.app","Emulator","P"
DATA "Acorn Electron with tape, ADFS/DFS and cartridges.","OS and BASIC ROMs (or os_basic.ic2).|Disc and Plus 1 ROMs are optional."
DATA "F12 / Alt+M: menu|F11 / Pause: BREAK|End: COPY","Ctrl+Alt+End","game.uef","normal"

DATA "Apple II","B:/apple2/","apple2.app","Emulator","P"
DATA "Enhanced Apple //e with 128K, floppy and hard disks.","ROMs built in; disk images in B:/apple2.|640x480 resolution."
DATA "F11: disks; F10: colours|F12: turbo (hold); Ctrl+Pause: reset|USB gamepad: joystick","Ctrl+Alt+End","","normal"

DATA "BBC Micro","B:/bbc/","bbc.app","Emulator","P"
DATA "BBC Micro Model B and Master 128, at 50 Hz.","ROMs built in; discs in disk/.|640x480 or 720x576."
DATA "F11: discs; F12: settings|Pause: BREAK; End: COPY|USB pad uses Z, X, :, /, Return, Space","Ctrl+Alt+End","disk/elite.ssd","normal"

DATA "Commodore 64","B:/c64/","c64.app","Emulator","P"
DATA "PAL Commodore 64 with 1541 drive, at 50 Hz.","ROMs built in; .prg/.d64/.g64/.d81/.crt."
DATA "F9: swap joysticks; F10: programs/disks|F11: RESTORE; Esc: RUN/STOP|Arrows or USB pad: joystick port 2","Ctrl+Alt+End","","normal"

DATA "CP/M","B:/cpm/","cpm.app","Emulator","P"
DATA "CP/M 2.2 with Z80 emulation and VT100 console.","640x480 resolution.|CP/M tools in B:/cpm/A/0."
DATA "At A0> type DIR or MBASIC.|F12: menu; W stops a hung program.","EXIT at A0> or F12, Q","-term adm3a","normal"

DATA "cURL","B:/curl/","curl.app","Network tool","P"
DATA "Transfer data using HTTP/HTTPS and forms.","OPTION WIFI; cacert.pem; correct clock."
DATA "F2: enter curl options and URL.|Output files use current directory.","Ctrl+C or command completion","-o B:/page.html https://example.com/","required"

DATA "Doom","B:/Doom/","doom.app","Game","P"
DATA "Doom engine with Freedoom Phase 1.","Freedoom WAD included; own WAD optional.|OPTION AUDIO for effects; no music."
DATA "Arrows: move; Ctrl: fire; Space: use|Shift: run; Alt+arrows: strafe|Esc: menu","Ctrl+C","-iwad doom.wad","normal"

DATA "Dragon","B:/dragon/","dragon.app","Emulator","P"
DATA "Dragon 32/64 with tapes, discs and cartridges.","Dragon ROMs required; ddos10.rom for discs."
DATA "F1 / Alt+M: menu|Esc: BREAK|Starts as Dragon 64.","Ctrl+Alt+End","-machine dragon32","normal"

DATA "GZIP","B:/zip/","gzip.app","Archive tool","P"
DATA "Compress or decompress .gz files.","Choose input/output files with options."
DATA "F2: enter arguments; -h shows options.|Use absolute paths to files outside zip/.","Ctrl+C or command completion","-h","required"

DATA "Heretic","B:/heretic/","heretic.app","Game","P"
DATA "Heretic engine with shareware episode 1.","heretic1.wad included; full WAD optional.|640x480; OPTION AUDIO; no music."
DATA "Arrows: move; Ctrl: fire; Space: use|Shift: run; Alt+arrows: strafe|[ / ]: choose item; Enter: use","Ctrl+C","","normal"

DATA "Hexen","B:/hexen/","hexen.app","Game","P"
DATA "Hexen: Beyond Heretic engine.","hexen.wad (full game or demo from ROM Manager).|640x480; OPTION AUDIO; no music."
DATA "Arrows: move; Ctrl: fire; Space: use|/ : jump; Backspace: use artifacts|[ / ]: select artifact; Enter: use","Ctrl+C","-iwad hexen.wad","normal"

DATA "Jupiter Ace","B:/ace/","ace.app","Emulator","P"
DATA "1982 Z80 home computer with Forth, not BASIC.","ROM built in; tapes/ and snaps/ for files."
DATA "Alt+M: menu; Esc: BREAK|Try 2 2 + . then Enter (prints 4).|VLIST lists Forth words.","Ctrl+Alt+End","","normal"

DATA "Maximite Orchestra","B:/orchestra/","orchestra.app","Music","P"
DATA "Virtual band with chords, styles and instruments.","USB mouse/touch screen; 640x480.|OPTION AUDIO; keep instrument folders."
DATA "Song > Demo: demonstration|Play: start band; choose chords and style|Touch/click/key: stop demo","Quit button","-demo","normal"

DATA "MicroPython","B:/","micropython.app","Programming","P"
DATA "MicroPython with graphics, audio, GPIO and more.","Flash at /; SD card at /sd; USB at /usb.|WiFi optional."
DATA "Ctrl+C: interrupt Python program.|Use the Python interactive prompt.","machine.reset() resets the system","script.py","normal"

DATA "MSX","B:/msx/","msx.app","Emulator","P"
DATA "MSX and MSX2 with cartridge and disk support.","C-BIOS built in for cartridges.|MSX BASIC needs extra ROMs; disk.rom for disks."
DATA "F12: menu; F11: arrow-key joystick|End: STOP; Page Up: SELECT|Left Alt: GRAPH","Ctrl+Alt+End","game.rom","normal"

DATA "Neural Network - Digits","B:/nn/","nn_digits.bas","BASIC demo","P"
DATA "Recognises hand-drawn digits using a trained network.","PSRAM; nn.mod and models/; 640x480."
DATA "Mouse or cursor keys and SPACE to draw.","End BASIC; run launcher again.","","basic"

DATA "Neural Network - XOR","B:/nn/","nn_xor.bas","BASIC demo","P"
DATA "Watch a small neural network learn XOR.","Keep the complete nn/ folder; 640x480."
DATA "Watch the training as it runs.","End BASIC; run launcher again.","","basic"

DATA "Nintendo NES","B:/nes/","nes.app","Emulator","P"
DATA "NES emulator using QuickNES, with free games.","Two free cartridges included; USB pad optional."
DATA "Arrows/WASD: move; X: A; Z: B|Enter: START; Space: SELECT|F12: menu; F11: cartridges","Ctrl+Alt+End or Ctrl+C","","normal"

DATA "Radio","B:/radio/","radio.app","Network / audio","P"
DATA "Internet radio and podcast player.","OPTION WIFI and AUDIO; cacert.pem."
DATA "Keyboard or USB touchscreen|B: go back in supported streams|See App User Guide for other keys.","See App User Guide; reset if necessary.","","normal"

DATA "ROM Download Manager","B:/","roms.bas","Setup tool","P"
DATA "Original ROM download manager by Peter Mather.","WiFi configured; curl, unzip and tar needed.|Fetch ROMs/data only as permitted."
DATA "Select ROM sets in the menu.|Can also install files used by GIT.","Q returns to MMBasic; run launcher again.","","basic"

DATA "ScummVM","B:/quest/","scummvm.app","Game","P"
DATA "FRANK Quest: LucasArts SCUMM v1-v7 games.","640x480; USB mouse; bring your own games.|Place each game in a folder under B:/quest."
DATA "Arrows/Enter: choose a game|Ctrl+Alt+Del: return to list|F5: save/restore menu","Ctrl+C","dott","normal"

DATA "SQL","B:/sql/","sql.app","Database tool","P"
DATA "SQLite command-line queries against databases.","Sample computers.db; sql.mod for SQL in BASIC."
DATA "F2: database filename and SQL statement.|-h includes column headings.","Command completion","B:/sql/computers.db SELECT name, year FROM computer","required"

DATA "SQL Example","B:/sql/","computers.bas","BASIC demo","P"
DATA "Read rows from a sample home computer database.","sql.mod and computers.db in sql/."
DATA "Launch the included MMBasic example.","Returns to MMBasic; run launcher again.","","basic"

DATA "TAR","B:/zip/","tar.app","Archive tool","P"
DATA "Read or create .tar and .tar.gz archives.","Choose archive and destination with options."
DATA "F2: enter arguments; -h shows options.|Use absolute paths to files outside zip/.","Ctrl+C or command completion","-h","required"

DATA "TRS-80","B:/trs80/","trs80.app","Emulator","P"
DATA "TRS-80 Models I, III, 4 and 4P.","640x480; Model I/III need ROMs.|4P boot ROM built in; needs system disk."
DATA "F7: menu; F10: reset|Shift+F10: power-on reset; Esc: BREAK|Home: CLEAR","F8 or Ctrl+Alt+End","-model 4p -disk0 ld4-631.dsk","normal"

DATA "UNZIP","B:/zip/","unzip.app","Archive tool","P"
DATA "Extract files from .zip archives.","Choose archive and extraction directory."
DATA "F2: enter arguments; -h shows options.|Use absolute paths to files outside zip/.","Ctrl+C or command completion","-h","required"

DATA "ZIP","B:/zip/","zip.app","Archive tool","P"
DATA "Create .zip archives.","Choose archive and input files with options."
DATA "F2: enter arguments; -h shows options.|Use absolute paths to files outside zip/.","Ctrl+C or command completion","-h","required"

DATA "ZX Spectrum","B:/spectrum/","spectrum.app","Emulator","P"
DATA "ZX Spectrum 48K/128K, at 50 Hz.","ROMs built in; tapes and snapshots in folder."
DATA "F1: menu; F5: open file; F6: tape|F3/F4: load/save snapshot; F11: reset|F9/F10: volume; F12: restart emulator","Ctrl+Alt+End","","normal"
