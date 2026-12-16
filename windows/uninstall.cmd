@echo off
reg delete "HKCU\Software\Classes\lampavlc" /f >nul 2>&1
rmdir /s /q "%LOCALAPPDATA%\LampaVLC" 2>nul
echo Lampa -^> VLC removed.
pause
