@echo off
rem Lampa -> VLC: registers lampavlc:// for the current user (no admin rights needed)
set "D=%LOCALAPPDATA%\LampaVLC"
if not exist "%D%" mkdir "%D%"
copy /y "%~dp0open.ps1" "%D%\" >nul
copy /y "%~dp0launcher.vbs" "%D%\" >nul
reg add "HKCU\Software\Classes\lampavlc" /ve /d "URL:Lampa VLC" /f >nul
reg add "HKCU\Software\Classes\lampavlc" /v "URL Protocol" /d "" /f >nul
reg add "HKCU\Software\Classes\lampavlc\shell\open\command" /ve /d "wscript.exe \"%D%\launcher.vbs\" \"%%1\"" /f >nul
echo.
echo Lampa -^> player installed: %D%
echo Now load the browser extension (folder "extension"), pick your player in its popup (folder "extension") and open lampa.mx
echo.
pause
