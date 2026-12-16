@echo off
rem Lampa Player: registers lampavlc:// for the current user (no admin rights needed)
set "D=%LOCALAPPDATA%\LampaPlayer"
if not exist "%D%" mkdir "%D%"
copy /y "%~dp0open.ps1" "%D%\" >nul
copy /y "%~dp0LampaPlayer.exe" "%D%\" >nul
del /q "%D%\launcher.vbs" 2>nul
"%D%\LampaPlayer.exe" /register
echo.
echo Lampa Player installed: %D%
echo Lampa: Settings - Extensions - add plugin https://scp-oss.github.io/LampaPlayer/ext-player.js
echo then Settings - Player - "(Windows)" and pick your player. Uninstall: uninstall.cmd
echo.
pause
