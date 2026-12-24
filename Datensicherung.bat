@echo off
chcp 850 >nul
setlocal EnableExtensions
title Datensicherung

rem ===========================================================
rem  Datensicherung auf externe Festplatte (per Doppelklick)
rem  Version 2.0, 24.12.2026, Marc Br„ndli
rem
rem  Einrichtung der Festplatte (einmalig):
rem    Auf der Festplatte einen Ordner "Datensicherung" anlegen
rem    und darin eine leere Datei "backup-ziel.txt".
rem    Daran erkennt das Skript die richtige Festplatte,
rem    egal welchen Laufwerksbuchstaben sie bekommt.
rem
rem  Gesichert wird der ganze Benutzerordner (Desktop, Dokumente,
rem  Bilder, Downloads, Musik, Videos usw.), ohne AppData.
rem  Liegen Dokumente, Bilder usw. an einem anderen Ort (z. B. auf
rem  Laufwerk D:), werden sie von dort gesichert.
rem  Aus AppData kommen nur dazu: Outlook-Datendateien (.pst),
rem  Outlook-Signaturen und Lesezeichen von Edge, Chrome, Firefox.
rem  Passwoerter werden NICHT gesichert.
rem  Dateien werden nur hinzugefuegt oder aktualisiert, in der
rem  Sicherung wird nie etwas geloescht.
rem
rem  Mit dem Parameter /shutdown wird der Computer nach einer
rem  erfolgreichen Sicherung heruntergefahren (bei Fehlern nicht,
rem  damit die Meldung sichtbar bleibt).
rem ===========================================================

rem Name der Person, die bei Problemen hilft:
set "HELFER=Marc"

set "AUS="
if /i "%~1"=="/shutdown" set "AUS=1"

color 1F
cls
echo.
echo   ==============================================
echo    DATENSICHERUNG
echo   ==============================================
echo.
echo   Suche die Backup-Festplatte ...

set "LW="
for %%L in (D E F G H I J K L M N O P Q R S T U V W X Y Z) do (
    if exist "%%L:\Datensicherung\backup-ziel.txt" set "LW=%%L:"
)
if not defined LW goto :keineplatte

set "ZIEL=%LW%\Datensicherung\%USERNAME%"
set "EXTRA=%ZIEL%\_Outlook und Browser"

:outlookpruefen
tasklist /FI "IMAGENAME eq OUTLOOK.EXE" 2>nul | find /I "OUTLOOK.EXE" >nul
if errorlevel 1 goto :sichern
color 6F
cls
echo.
echo   Outlook ist noch offen.
echo   Bitte Outlook schlieáen und dann eine Taste drcken.
echo.
pause >nul
goto :outlookpruefen

:sichern
color 1F
cls
echo.
echo   ==============================================
echo    DATENSICHERUNG
echo   ==============================================
echo.
echo   Gefunden: Laufwerk %LW%
echo.
echo   Die Sicherung l„uft. Beim ersten Mal kann das lange dauern.
echo   Bitte die Festplatte NICHT abziehen und dieses Fenster offen lassen.
echo   Laptop: ans Stromnetz anschlieáen und nicht zuklappen.
if defined AUS echo   Danach wird der Computer heruntergefahren.
echo.

rem Verhindert den Energiesparmodus, solange robocopy l„uft (2147483649 =
rem ES_CONTINUOUS + ES_SYSTEM_REQUIRED). Beendet sich danach von selbst.
start "" /b powershell -NoProfile -Command "Add-Type -Namespace B -Name W -MemberDefinition '[DllImport(\"kernel32.dll\")] public static extern uint SetThreadExecutionState(uint f);'; do { [B.W]::SetThreadExecutionState(2147483649); Start-Sleep 3 } while (Get-Process robocopy -ErrorAction SilentlyContinue)" <nul >nul 2>&1

robocopy "%USERPROFILE%" "%ZIEL%" /E /XJ /FFT /DCOPY:T /R:1 /W:1 /MT:4 /XA:SH /XD "%USERPROFILE%\AppData" /XF "~$*" "*.tmp" /NP /NFL /NDL /UNILOG:"%LW%\Datensicherung\protokoll-letzte-sicherung.txt"
set "RC=%ERRORLEVEL%"

rem Pers”nliche Ordner, die nicht im Benutzerordner liegen:
for /f "usebackq tokens=1,* delims=|" %%A in (`powershell -NoProfile -Command "$k = Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders'; $n = @{ 'Desktop'='Desktop'; 'Personal'='Documents'; 'My Pictures'='Pictures'; 'My Music'='Music'; 'My Video'='Videos'; '{374DE290-123F-4565-9164-39C4925E467B}'='Downloads' }; foreach ($i in $n.Keys) { $p = $k.$i; if ($p -and -not $p.StartsWith($env:USERPROFILE + '\', 'OrdinalIgnoreCase')) { $n[$i] + '|' + $p.TrimEnd('\') } }"`) do call :umgeleitet "%%A" "%%B"

call :extra "%LOCALAPPDATA%\Microsoft\Outlook" "%EXTRA%\Outlook-Daten" "*.pst" 1
call :extra "%APPDATA%\Microsoft\Signatures" "%EXTRA%\Outlook-Signaturen" "*.*" 5
call :extra "%LOCALAPPDATA%\Microsoft\Edge\User Data" "%EXTRA%\Lesezeichen Edge" "Bookmarks" 2
call :extra "%LOCALAPPDATA%\Google\Chrome\User Data" "%EXTRA%\Lesezeichen Chrome" "Bookmarks" 2
call :extra "%APPDATA%\Mozilla\Firefox\Profiles" "%EXTRA%\Lesezeichen Firefox" "bookmarks-*.jsonlz4" 3

if %RC% GEQ 8 goto :fehler

> "%LW%\Datensicherung\letzte-sicherung.txt" echo Letzte erfolgreiche Sicherung: %date% %time:~0,5%

echo   Sicherung abgeschlossen. Die Festplatte wird ausgeworfen ...
rem PowerShell muss offen bleiben, bis das Auswerfen durch ist (max. 10 s).
powershell -NoProfile -Command "(New-Object -ComObject Shell.Application).Namespace(17).ParseName('%LW%\').InvokeVerb('Eject'); for ($i = 0; $i -lt 10 -and (Test-Path '%LW%\'); $i++) { Start-Sleep 1 }" >nul 2>&1

color 2F
cls
echo.
echo   ==============================================
echo    FERTIG - die Sicherung war erfolgreich.
echo   ==============================================
echo.
if exist "%LW%\Datensicherung\backup-ziel.txt" goto :manuellauswerfen
echo   Die Festplatte kann jetzt abgezogen werden.
if defined AUS goto :herunterfahren
goto :ende

:manuellauswerfen
if defined AUS echo   Die Festplatte erst abziehen, wenn der Computer aus ist.
if defined AUS goto :herunterfahren
echo   Bitte die Festplatte noch auswerfen:
echo   Unten rechts auf das USB-Symbol klicken und "Auswerfen" w„hlen.
echo   Danach kann sie abgezogen werden.
goto :ende

:herunterfahren
echo.
echo   Der Computer wird in 60 Sekunden heruntergefahren.
echo   Taste A = abbrechen, Taste J = jetzt herunterfahren.
choice /C AJ /N /T 60 /D J >nul
if not "%ERRORLEVEL%"=="2" goto :abgebrochen
rem Ohne Wartezeit, sonst schlieát Windows offene Programme ohne Rckfrage.
shutdown /s /t 0
exit /b

:abgebrochen
echo.
echo   Das Herunterfahren wurde abgebrochen.
set "AUS="
if exist "%LW%\Datensicherung\backup-ziel.txt" goto :manuellauswerfen
goto :ende

:keineplatte
color 4F
cls
echo.
echo   ==============================================
echo    Die Backup-Festplatte wurde nicht gefunden.
echo   ==============================================
echo.
echo   Bitte die Festplatte einstecken, 10 Sekunden warten
echo   und dann nochmals doppelklicken.
goto :ende

:fehler
color 4F
cls
echo.
echo   ==============================================
echo    ACHTUNG - bei der Sicherung gab es Probleme.
echo   ==============================================
echo.
echo   Ein Teil der Dateien konnte nicht gesichert werden.
echo   Meistens war eine Datei noch in einem Programm offen.
echo.
echo   Bitte alle Programme schlieáen und nochmals doppelklicken.
echo   Kommt die Meldung wieder, ist vielleicht die Festplatte voll.
echo   Dann bitte bei %HELFER% melden. Fehlercode: %RC%
if exist "%LW%\Datensicherung\protokoll-letzte-sicherung.txt" echo   Details: %LW%\Datensicherung\protokoll-letzte-sicherung.txt
goto :ende

:ende
echo.
pause
exit /b

rem --- Unterprogramm: Quelle, Ziel, Dateimuster, Ordnertiefe ---
:extra
if not exist "%~1\" exit /b 0
robocopy "%~1" "%~2" "%~3" /S /LEV:%~4 /XJ /FFT /R:1 /W:1 /NP /NFL /NDL /UNILOG+:"%LW%\Datensicherung\protokoll-letzte-sicherung.txt" >nul
if errorlevel 8 if %RC% LSS 8 set "RC=8"
exit /b 0

rem --- Unterprogramm: Ordnername in der Sicherung, Quelle ---
:umgeleitet
robocopy "%~2" "%ZIEL%\%~1" /E /XJ /FFT /DCOPY:T /R:1 /W:1 /MT:4 /XA:SH /XF "~$*" "*.tmp" /NP /NFL /NDL /UNILOG+:"%LW%\Datensicherung\protokoll-letzte-sicherung.txt" >nul
if errorlevel 8 if %RC% LSS 8 set "RC=8"
exit /b 0
