@ECHO OFF
rem Sicherungsskript V1.1
rem 18.02.2015
rem Marc Brändli

set "datum=%date:~-4%%date:~-7,2%%date:~-10,2%" 
set "zeit=%time:~0,2%%time:~3,2%%time:~6,2%" 
set "zeit=0%zeit: =%" 


set Quelle01="C:\Users"
set Ziel01="E:\Backup_Users"
set Logfile="E:\Backup_Users\Logfiles\robocopy_log_%datum%_%zeit%.txt"

echo Starte Sicherungsskript...

robocopy %Quelle01% %Ziel01% /E /XA:SH /XD AppData /XJ /R:5 /W:15 /MT:32 /NP /ETA /LOG:%Logfile%

echo.
echo Sicherung abgeschlossen. Ohne Eingabe wird der PC in 5 Min Heruntergefahren.
shutdown -s -t 300
echo.
pause
shutdown -a
echo.
echo Herunterfahren wurde abgebrochen.
echo.
pause
