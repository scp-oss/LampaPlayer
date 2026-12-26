Unicode true
SetCompressor /SOLID lzma
!include "MUI2.nsh"
!include "Sections.nsh"
!include "LogicLib.nsh"
!define APP "Lampa → внешний плеер"
!define VER "1.6.5"
!define AUTOLAUNCH '[{"allowed_origins":["http://lampa.mx","https://lampa.mx","http://lampa.app","https://lampa.app"],"protocol":"lampavlc"}]'
!define UNINST "Software\Microsoft\Windows\CurrentVersion\Uninstall\LampaPlayer"
!define PLUGIN "https://scp-oss.github.io/LampaPlayer/ext-player.js"
!define HOWTO "https://github.com/scp-oss/LampaPlayer#установка"
Name "${APP}"
OutFile "LampaPlayer-Setup-${VER}.exe"
RequestExecutionLevel user
InstallDir "$LOCALAPPDATA\LampaPlayer"
Icon "app.ico"
UninstallIcon "app.ico"
VIProductVersion "1.6.5.0"
VIAddVersionKey "ProductName" "Lampa Player"
VIAddVersionKey "FileDescription" "Lampa → внешний плеер (установщик)"
VIAddVersionKey "FileVersion" "${VER}"
VIAddVersionKey "ProductVersion" "${VER}"
VIAddVersionKey "LegalCopyright" "MIT"

!define MUI_ICON "app.ico"
!define MUI_UNICON "app.ico"
!define MUI_WELCOMEPAGE_TITLE "Lampa → внешний плеер"
!define MUI_WELCOMEPAGE_TEXT "Видео из Lampa (lampa.mx) будет открываться в mpv, VLC, MPC-HC, MPC-BE, PotPlayer или KMPlayer.$\r$\n$\r$\nУстановщик регистрирует ссылки lampavlc:// для вашего пользователя (без прав администратора) и, если отметить, скачивает и ставит плеер.$\r$\n$\r$\nПотом в Lampa нужно один раз добавить плагин — в конце откроется инструкция."
!insertmacro MUI_PAGE_WELCOME
!define MUI_COMPONENTSPAGE_TEXT_TOP "Отметьте плееры, которые нужно скачать и поставить. mpv ставится без прав администратора; для остальных Windows спросит разрешение."
!define MUI_COMPONENTSPAGE_NODESC
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_TITLE "Осталось добавить плагин в Lampa"
!define MUI_FINISHPAGE_TEXT "Lampa → Настройки → Расширения → Добавить плагин:$\r$\n${PLUGIN}$\r$\n(ссылка уже в буфере обмена)$\r$\n$\r$\nПотом: Настройки → Плеер → «Тип плеера (Windows)»."
!define MUI_FINISHPAGE_RUN
!define MUI_FINISHPAGE_RUN_FUNCTION OpenHowto
!define MUI_FINISHPAGE_RUN_TEXT "Открыть инструкцию на GitHub"
!insertmacro MUI_PAGE_FINISH
!define MUI_UNCONFIRMPAGE_TEXT_TOP "Будут удалены ссылки lampavlc:// и файлы программы (и mpv, если его ставил этот установщик). Плагин удалите в Lampa: Настройки → Расширения."
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "Russian"

!macro AutoLaunch KEY
  ReadRegStr $0 HKCU "${KEY}" "AutoLaunchProtocolsFromOrigins"
  ${If} $0 == ""
  ${OrIf} $0 == '${AUTOLAUNCH}'
    WriteRegStr HKCU "${KEY}" "AutoLaunchProtocolsFromOrigins" '${AUTOLAUNCH}'
  ${Else}
    DetailPrint "${KEY}: уже есть своё AutoLaunchProtocolsFromOrigins — не трогаю"
  ${EndIf}
!macroend
!macro UnAutoLaunch KEY
  ReadRegStr $0 HKCU "${KEY}" "AutoLaunchProtocolsFromOrigins"
  ${If} $0 == '${AUTOLAUNCH}'
    DeleteRegValue HKCU "${KEY}" "AutoLaunchProtocolsFromOrigins"
    DeleteRegKey /ifempty HKCU "${KEY}"
  ${EndIf}
!macroend

Section "-Install"
  SetOutPath "$INSTDIR"
  File "windows\open.ps1"
  File "windows\install-player.ps1"
  File "windows\LampaPlayer.exe"
  File "README_RU.txt"
  File "app.ico"
  ; от прежних версий: папка называлась LampaVLC — свой players.txt переносим, старую папку убираем
  ${If} ${FileExists} "$LOCALAPPDATA\LampaVLC\players.txt"
  ${AndIfNot} ${FileExists} "$INSTDIR\players.txt"
    CopyFiles /SILENT "$LOCALAPPDATA\LampaVLC\players.txt" "$INSTDIR\players.txt"
  ${EndIf}
  RMDir /r "$LOCALAPPDATA\LampaVLC"
  Delete "$INSTDIR\launcher.vbs"
  RMDir /r "$INSTDIR\extension"
  Delete "$SMPROGRAMS\Lampa Player\Папка расширения.lnk"
  WriteRegStr HKCU "Software\Classes\lampavlc" "" "URL:Lampa Player"
  WriteRegStr HKCU "Software\Classes\lampavlc" "URL Protocol" ""
  WriteRegStr HKCU "Software\Classes\lampavlc\DefaultIcon" "" '"$INSTDIR\LampaPlayer.exe",0'
  WriteRegStr HKCU "Software\Classes\lampavlc\shell\open\command" "" '"$INSTDIR\LampaPlayer.exe" "%1"'
  WriteUninstaller "$INSTDIR\uninstall.exe"
  WriteRegStr HKCU "${UNINST}" "DisplayName" "${APP}"
  WriteRegStr HKCU "${UNINST}" "DisplayVersion" "${VER}"
  WriteRegStr HKCU "${UNINST}" "Publisher" "scp-oss"
  WriteRegStr HKCU "${UNINST}" "DisplayIcon" "$INSTDIR\app.ico"
  WriteRegStr HKCU "${UNINST}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${UNINST}" "UninstallString" '"$INSTDIR\uninstall.exe"'
  WriteRegDWORD HKCU "${UNINST}" "NoModify" 1
  WriteRegDWORD HKCU "${UNINST}" "NoRepair" 1
  WriteRegDWORD HKCU "${UNINST}" "EstimatedSize" 64
  CreateDirectory "$SMPROGRAMS\Lampa Player"
  CreateShortcut "$SMPROGRAMS\Lampa Player\Инструкция.lnk" "$INSTDIR\README_RU.txt"
  CreateShortcut "$SMPROGRAMS\Lampa Player\Удалить Lampa Player.lnk" "$INSTDIR\uninstall.exe"
  ; Chrome/Edge: lampa.mx открывает lampavlc:// без вопроса «Открыть приложение?» (на http-сайте галки «всегда» нет).
  ; Политика пользователя; чужое значение не трогаем.
  !insertmacro AutoLaunch "Software\Policies\Google\Chrome"
  !insertmacro AutoLaunch "Software\Policies\Microsoft\Edge"
SectionEnd

!macro GetPlayer ID LABEL
  DetailPrint "Скачиваю ${LABEL}…"
  nsExec::ExecToLog `powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "$INSTDIR\install-player.ps1" -Player ${ID}`
  Pop $0
  ${If} $0 == 0
    DetailPrint "${LABEL}: установлен"
  ${Else}
    DetailPrint "${LABEL}: не вышло, открыта страница загрузки"
  ${EndIf}
!macroend

SectionGroup /e "Скачать и установить плеер" grpPlayers
  Section /o "mpv — без прав администратора, в AppData" secMpv
    !insertmacro GetPlayer mpv "mpv"
  SectionEnd
  Section /o "VLC" secVlc
    !insertmacro GetPlayer vlc "VLC"
  SectionEnd
  Section /o "MPC-HC" secMpcHc
    !insertmacro GetPlayer mpc-hc "MPC-HC"
  SectionEnd
  Section /o "MPC-BE" secMpcBe
    !insertmacro GetPlayer mpc-be "MPC-BE"
  SectionEnd
  Section /o "PotPlayer" secPot
    !insertmacro GetPlayer potplayer "PotPlayer"
  SectionEnd
  Section /o "KMPlayer (откроется страница загрузки)" secKmp
    !insertmacro GetPlayer kmplayer "KMPlayer"
  SectionEnd
SectionGroupEnd

!macro Have SEC LABEL F1 F2 F3
  ${If} ${FileExists} "${F1}"
  ${OrIf} ${FileExists} "${F2}"
  ${OrIf} ${FileExists} "${F3}"
    SectionSetText ${SEC} "${LABEL} — уже установлен"
    IntOp $1 $1 + 1
  ${EndIf}
!macroend

Function .onInit
  StrCpy $1 0
  !insertmacro Have ${secMpv} "mpv" "$LOCALAPPDATA\Programs\mpv\mpv.exe" "C:\mpv\mpv.exe" "$PROGRAMFILES64\mpv\mpv.exe"
  !insertmacro Have ${secVlc} "VLC" "$PROGRAMFILES64\VideoLAN\VLC\vlc.exe" "$PROGRAMFILES32\VideoLAN\VLC\vlc.exe" "$LOCALAPPDATA\Programs\VideoLAN\VLC\vlc.exe"
  !insertmacro Have ${secMpcHc} "MPC-HC" "$PROGRAMFILES64\MPC-HC\mpc-hc64.exe" "$PROGRAMFILES32\MPC-HC\mpc-hc.exe" "$PROGRAMFILES64\K-Lite Codec Pack\MPC-HC64\mpc-hc64.exe"
  !insertmacro Have ${secMpcBe} "MPC-BE" "$PROGRAMFILES64\MPC-BE x64\mpc-be64.exe" "$PROGRAMFILES64\MPC-BE\mpc-be64.exe" "$PROGRAMFILES32\MPC-BE\mpc-be.exe"
  !insertmacro Have ${secPot} "PotPlayer" "$PROGRAMFILES64\DAUM\PotPlayer\PotPlayerMini64.exe" "$PROGRAMFILES32\DAUM\PotPlayer\PotPlayerMini.exe" "$PROGRAMFILES64\PotPlayer\PotPlayerMini64.exe"
  !insertmacro Have ${secKmp} "KMPlayer" "$PROGRAMFILES64\KMPlayer 64X\KMPlayer64.exe" "$PROGRAMFILES32\KMPlayer\KMPlayer.exe" "$PROGRAMFILES32\The KMPlayer\KMPlayer.exe"
  ; ни одного плеера нет — mpv отмечен сам
  ${If} $1 == 0
    SectionSetFlags ${secMpv} ${SF_SELECTED}
  ${EndIf}
FunctionEnd

Function OpenHowto
  nsExec::Exec `powershell.exe -NoProfile -WindowStyle Hidden -Command "Set-Clipboard -Value '${PLUGIN}'"`
  Pop $0
  ExecShell "open" "${HOWTO}"
FunctionEnd

Section "Uninstall"
  !insertmacro UnAutoLaunch "Software\Policies\Google\Chrome"
  !insertmacro UnAutoLaunch "Software\Policies\Microsoft\Edge"
  DeleteRegKey HKCU "Software\Classes\lampavlc"
  DeleteRegKey HKCU "${UNINST}"
  RMDir /r "$SMPROGRAMS\Lampa Player"
  ; mpv — только если его ставил этот установщик
  ${If} ${FileExists} "$LOCALAPPDATA\Programs\mpv\.lampaplayer"
    RMDir /r "$LOCALAPPDATA\Programs\mpv"
    DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\App Paths\mpv.exe"
  ${EndIf}
  Delete "$INSTDIR\open.ps1"
  Delete "$INSTDIR\install-player.ps1"
  Delete "$INSTDIR\launcher.vbs"
  Delete "$INSTDIR\LampaPlayer.exe"
  Delete "$INSTDIR\README_RU.txt"
  Delete "$INSTDIR\app.ico"
  Delete "$INSTDIR\players.txt"
  Delete "$INSTDIR\install-player.log"
  RMDir /r "$LOCALAPPDATA\LampaVLC"
  RMDir /r "$INSTDIR\extension"
  Delete "$INSTDIR\uninstall.exe"
  RMDir "$INSTDIR"
SectionEnd
