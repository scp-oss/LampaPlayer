@echo off
rem Lampa Player: full removal for the current user
if exist "%LOCALAPPDATA%\LampaPlayer\uninstall.exe" ( start "" "%LOCALAPPDATA%\LampaPlayer\uninstall.exe" & exit /b )
reg delete "HKCU\Software\Classes\lampavlc" /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall\LampaPlayer" /f >nul 2>&1
rmdir /s /q "%APPDATA%\Microsoft\Windows\Start Menu\Programs\Lampa Player" 2>nul
rmdir /s /q "%LOCALAPPDATA%\LampaPlayer" 2>nul
rmdir /s /q "%LOCALAPPDATA%\LampaVLC" 2>nul
echo Lampa Player removed. Remove the plugin in Lampa: Settings - Extensions.
pause
