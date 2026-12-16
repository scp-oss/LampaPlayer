Unicode true
SetCompressor /SOLID lzma
!include "MUI2.nsh"
!include "Sections.nsh"
!include "LogicLib.nsh"
Var BR_chrome
Var BR_edge
Var BR_yandex
Var BR_opera
Var BR_brave
Var BR_vivaldi
!define APP "Lampa → внешний плеер"
!define VER "1.5.0"
!define UNINST "Software\Microsoft\Windows\CurrentVersion\Uninstall\LampaPlayer"
Name "${APP}"
OutFile "LampaPlayer-Setup-${VER}.exe"
RequestExecutionLevel user
InstallDir "$LOCALAPPDATA\LampaVLC"
Icon "app.ico"
UninstallIcon "app.ico"
VIProductVersion "1.5.0.0"
VIAddVersionKey "ProductName" "Lampa Player"
VIAddVersionKey "FileDescription" "Lampa → внешний плеер (установщик)"
VIAddVersionKey "FileVersion" "${VER}"
VIAddVersionKey "ProductVersion" "${VER}"
VIAddVersionKey "LegalCopyright" "MIT"

!define MUI_ICON "app.ico"
!define MUI_UNICON "app.ico"
!define MUI_WELCOMEPAGE_TITLE "Lampa → внешний плеер"
!define MUI_WELCOMEPAGE_TEXT "Видео из Lampa (lampa.mx) будет открываться в VLC, mpv, MPC-HC, MPC-BE, PotPlayer или KMPlayer.$\r$\n$\r$\nУстановщик:$\r$\n • регистрирует ссылки lampavlc:// для вашего пользователя (без прав администратора);$\r$\n • кладёт расширение для браузера в папку программы.$\r$\n$\r$\nПосле установки расширение нужно один раз подключить в браузере — инструкция будет на последнем шаге."
!insertmacro MUI_PAGE_WELCOME
!define MUI_COMPONENTSPAGE_TEXT_TOP "Плагин для Lampa подходит любому браузеру. Расширение браузера — запасной вариант: для отмеченных браузеров откроется страница расширений."
!define MUI_COMPONENTSPAGE_NODESC
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_TITLE "Осталось выбрать плеер в Lampa"
!define MUI_FINISHPAGE_TEXT "Проще всего — плагин Lampa (без режима разработчика):$\r$\nLampa → Настройки → Расширения → Добавить плагин →$\r$\nhttps://scp-oss.github.io/LampaPlayer/ext-player.js$\r$\nзатем Настройки → Плеер → «Внешний плеер (Windows)».$\r$\n(ссылка на плагин уже в буфере обмена)$\r$\n$\r$\nИли расширение браузера: страница расширений → «Режим разработчика» → «Загрузить распакованное» → $INSTDIR\extension$\r$\n$\r$\nПри первом видео браузер спросит «Открыть приложение?» — «Всегда разрешать»."
!define MUI_FINISHPAGE_RUN
!define MUI_FINISHPAGE_RUN_FUNCTION OpenBrowsers
!define MUI_FINISHPAGE_RUN_TEXT "Скопировать ссылку на плагин и открыть выбранное (браузеры, загрузки плееров)"
!define MUI_FINISHPAGE_SHOWREADME "$INSTDIR\README_RU.txt"
!define MUI_FINISHPAGE_SHOWREADME_TEXT "Показать инструкцию"
!define MUI_FINISHPAGE_SHOWREADME_NOTCHECKED
!insertmacro MUI_PAGE_FINISH
!define MUI_UNCONFIRMPAGE_TEXT_TOP "Будут удалены ссылки lampavlc:// и файлы программы. Само расширение удалите в браузере (страница расширений → «Удалить»)."
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "Russian"

Section "-Install"
  SetOutPath "$INSTDIR"
  File "windows\open.ps1"
  File "windows\LampaPlayer.exe"
  Delete "$INSTDIR\launcher.vbs"
  File "README_RU.txt"
  File "app.ico"
  SetOutPath "$INSTDIR\extension"
  File /r "extension\*.*"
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
  CreateShortcut "$SMPROGRAMS\Lampa Player\Папка расширения.lnk" "$INSTDIR\extension"
  CreateShortcut "$SMPROGRAMS\Lampa Player\Инструкция.lnk" "$INSTDIR\README_RU.txt"
  CreateShortcut "$SMPROGRAMS\Lampa Player\Удалить Lampa Player.lnk" "$INSTDIR\uninstall.exe"
SectionEnd

SectionGroup "Расширение браузера (запасной вариант)" grpBrowsers
  Section "Google Chrome" secChrome
  SectionEnd
  Section "Microsoft Edge" secEdge
  SectionEnd
  Section "Яндекс Браузер" secYandex
  SectionEnd
  Section "Opera" secOpera
  SectionEnd
  Section "Brave" secBrave
  SectionEnd
  Section "Vivaldi" secVivaldi
  SectionEnd
SectionGroupEnd

SectionGroup /e "Скачать плеер (откроется страница загрузки)" grpPlayers
  Section /o "VLC — videolan.org" secGetVlc
  SectionEnd
  Section /o "mpv — сборки для Windows (архив .7z, распаковать в C:\mpv)" secGetMpv
  SectionEnd
SectionGroupEnd

!macro FindBrowser VAR EXE CAND1 CAND2
  StrCpy ${VAR} ""
  ReadRegStr ${VAR} HKCU "Software\Microsoft\Windows\CurrentVersion\App Paths\${EXE}" ""
  ${If} ${VAR} == ""
    ReadRegStr ${VAR} HKLM "Software\Microsoft\Windows\CurrentVersion\App Paths\${EXE}" ""
  ${EndIf}
  ${If} ${VAR} != ""
  ${AndIfNot} ${FileExists} ${VAR}
    StrCpy ${VAR} ""
  ${EndIf}
  ${If} ${VAR} == ""
  ${AndIf} ${FileExists} "${CAND1}"
    StrCpy ${VAR} "${CAND1}"
  ${EndIf}
  ${If} ${VAR} == ""
  ${AndIf} ${FileExists} "${CAND2}"
    StrCpy ${VAR} "${CAND2}"
  ${EndIf}
!macroend

!macro MarkSection SEC VAR LABEL
  ${If} ${VAR} == ""
    SectionSetText ${SEC} "${LABEL} — не найден"
    SectionSetFlags ${SEC} ${SF_RO}
  ${Else}
    SectionSetFlags ${SEC} 0
  ${EndIf}
!macroend

Function .onInit
  !insertmacro FindBrowser $BR_chrome "chrome.exe" "$PROGRAMFILES64\Google\Chrome\Application\chrome.exe" "$LOCALAPPDATA\Google\Chrome\Application\chrome.exe"
  !insertmacro FindBrowser $BR_edge "msedge.exe" "$PROGRAMFILES32\Microsoft\Edge\Application\msedge.exe" "$PROGRAMFILES64\Microsoft\Edge\Application\msedge.exe"
  !insertmacro FindBrowser $BR_yandex "browser.exe" "$LOCALAPPDATA\Yandex\YandexBrowser\Application\browser.exe" "$PROGRAMFILES64\Yandex\YandexBrowser\Application\browser.exe"
  !insertmacro FindBrowser $BR_opera "opera.exe" "$LOCALAPPDATA\Programs\Opera\opera.exe" "$PROGRAMFILES64\Opera\opera.exe"
  !insertmacro FindBrowser $BR_brave "brave.exe" "$PROGRAMFILES64\BraveSoftware\Brave-Browser\Application\brave.exe" "$LOCALAPPDATA\BraveSoftware\Brave-Browser\Application\brave.exe"
  !insertmacro FindBrowser $BR_vivaldi "vivaldi.exe" "$LOCALAPPDATA\Vivaldi\Application\vivaldi.exe" "$PROGRAMFILES64\Vivaldi\Application\vivaldi.exe"
  !insertmacro MarkSection ${secChrome} $BR_chrome "Google Chrome"
  !insertmacro MarkSection ${secEdge} $BR_edge "Microsoft Edge"
  !insertmacro MarkSection ${secYandex} $BR_yandex "Яндекс Браузер"
  !insertmacro MarkSection ${secOpera} $BR_opera "Opera"
  !insertmacro MarkSection ${secBrave} $BR_brave "Brave"
  !insertmacro MarkSection ${secVivaldi} $BR_vivaldi "Vivaldi"
  ; плееры: если не найдены — галочка «скачать» стоит сама
  StrCpy $0 ""
  ReadRegStr $0 HKLM "Software\VideoLAN\VLC" "InstallDir"
  ${If} $0 == ""
    SetRegView 64
    ReadRegStr $0 HKLM "Software\VideoLAN\VLC" "InstallDir"
    SetRegView 32
  ${EndIf}
  ${If} $0 == ""
  ${AndIfNot} ${FileExists} "$PROGRAMFILES64\VideoLAN\VLC\vlc.exe"
  ${AndIfNot} ${FileExists} "$PROGRAMFILES32\VideoLAN\VLC\vlc.exe"
    SectionSetFlags ${secGetVlc} ${SF_SELECTED}
  ${EndIf}
  ${IfNot} ${FileExists} "$PROGRAMFILES64\mpv\mpv.exe"
  ${AndIfNot} ${FileExists} "$LOCALAPPDATA\Programs\mpv\mpv.exe"
  ${AndIfNot} ${FileExists} "C:\mpv\mpv.exe"
  ${AndIfNot} ${FileExists} "$PROFILE\scoop\apps\mpv\current\mpv.exe"
    SectionSetFlags ${secGetMpv} ${SF_SELECTED}
  ${EndIf}
FunctionEnd

!macro OpenIfChosen SEC VAR URL
  ${If} ${SectionIsSelected} ${SEC}
  ${AndIf} ${VAR} != ""
    Exec '"${VAR}" ${URL}'
    Sleep 700
  ${EndIf}
!macroend

Function OpenBrowsers
  ; путь к папке расширения — в буфер обмена (PowerShell понимает Unicode-пути)
  nsExec::Exec `powershell.exe -NoProfile -WindowStyle Hidden -Command "Set-Clipboard -Value 'https://scp-oss.github.io/LampaPlayer/ext-player.js'"`
  Pop $0
  ExecShell "open" "$INSTDIR\extension"
  !insertmacro OpenIfChosen ${secChrome} $BR_chrome "chrome://extensions"
  !insertmacro OpenIfChosen ${secEdge} $BR_edge "edge://extensions"
  !insertmacro OpenIfChosen ${secYandex} $BR_yandex "browser://extensions"
  !insertmacro OpenIfChosen ${secOpera} $BR_opera "opera://extensions"
  !insertmacro OpenIfChosen ${secBrave} $BR_brave "brave://extensions"
  !insertmacro OpenIfChosen ${secVivaldi} $BR_vivaldi "vivaldi://extensions"
  ${If} ${SectionIsSelected} ${secGetVlc}
    ExecShell "open" "https://www.videolan.org/vlc/download-windows.html"
  ${EndIf}
  ${If} ${SectionIsSelected} ${secGetMpv}
    ExecShell "open" "https://github.com/shinchiro/mpv-winbuild-cmake/releases/latest"
  ${EndIf}
FunctionEnd

Section "Uninstall"
  DeleteRegKey HKCU "Software\Classes\lampavlc"
  DeleteRegKey HKCU "${UNINST}"
  RMDir /r "$SMPROGRAMS\Lampa Player"
  Delete "$INSTDIR\open.ps1"
  Delete "$INSTDIR\launcher.vbs"
  Delete "$INSTDIR\LampaPlayer.exe"
  Delete "$INSTDIR\README_RU.txt"
  Delete "$INSTDIR\app.ico"
  RMDir /r "$INSTDIR\extension"
  Delete "$INSTDIR\uninstall.exe"
  RMDir "$INSTDIR"
SectionEnd
