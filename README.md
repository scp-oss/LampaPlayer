# LampaPlayer — Lampa → внешний плеер (Windows)

Видео из [Lampa](https://lampa.mx) в браузере на Windows открывается в **mpv, VLC, MPC-HC, MPC-BE, PotPlayer или KMPlayer**
вместо встроенного плеера. У VLC и mpv — с названием, у сериала следующие серии в очереди.

Состоит из двух частей: **плагин Lampa** и **LampaPlayer** — маленький регистратор ссылок `lampavlc://`, который запускает плеер.

## Установка

1. Скачайте и запустите **LampaPlayer-Setup** со страницы [Releases](https://github.com/scp-oss/LampaPlayer/releases/latest)
   (права администратора не нужны). На шаге «Скачать и установить плеер» отметьте нужные:
   - **mpv** — скачивается и ставится сам в `%LOCALAPPDATA%\Programs\mpv` (сборка [shinchiro](https://github.com/shinchiro/mpv-winbuild-cmake)), без прав администратора, с настройками HDR (`portable_config/mpv.conf`: рендер gpu-next, на HDR-мониторе — HDR, на обычном — тонмаппинг);
   - **VLC, MPC-HC, MPC-BE, PotPlayer** — скачивается официальный установщик (Windows спросит права администратора);
   - **KMPlayer** — откроется страница загрузки.

   Если плеера на компьютере нет совсем, mpv отмечен сразу.
2. Lampa → **Настройки → Расширения → Добавить плагин**:
   ```
   https://scp-oss.github.io/LampaPlayer/ext-player.js
   ```
3. Lampa → **Настройки → Плеер** → «Тип плеера (Windows)» (отдельно для видео, IPTV и торрентов) → выбрать плеер.

При первом видео браузер спросит «Открыть приложение Lampa Player?» — «Открыть».
Если открывать Lampa по **https**://lampa.mx, можно отметить «Всегда разрешать».

Плеер стоит в нестандартной папке — создайте `%LOCALAPPDATA%\LampaPlayer\players.txt` со строкой вида
`mpv=D:\Apps\mpv\mpv.exe` (имена: vlc, mpv, mpc-hc, mpc-be, potplayer, kmplayer).

Chrome и Edge больше не спрашивают «Открыть приложение Lampa Player?»: установщик ставит политику пользователя `AutoLaunchProtocolsFromOrigins` (lampa.mx и lampa.app → `lampavlc://`). На http://lampa.mx галки «всегда открывать» у Chrome нет — поэтому так. Если у вас уже задано своё значение этой политики, установщик его не меняет. Применяется после перезапуска браузера (проверка — `chrome://policy`).

## Удаление

- Параметры → Приложения → «Lampa → внешний плеер», или
- Пуск → Lampa Player → «Удалить Lampa Player», или
- `%LOCALAPPDATA%\LampaPlayer\LampaPlayer.exe /uninstall` (без установщика — `windows\uninstall.cmd`).

mpv, поставленный установщиком, удаляется вместе с ним. Плагин удалите в Lampa: Настройки → Расширения.

## Состав

| Путь | |
|---|---|
| `ext-player.js` | плагин Lampa (GitHub Pages; копия в `lampa-plugin/`) |
| `windows/LampaPlayer.exe` (исходник `src/`) | обработчик `lampavlc://` («Lampa Player»); `/register`, `/uninstall` |
| `windows/open.ps1` | запуск плеера: принимает только http(s)-ссылки, плеер — только из списка |
| `windows/install-player.ps1` | скачивание и установка плееров с официальных источников |
| `windows/install.cmd`, `uninstall.cmd` | установка/удаление без установщика |
| `setup.nsi` | установщик NSIS |

## Сборка

```
# LampaPlayer.exe
docker run --rm -v "$PWD/src:/src" -w /src mcr.microsoft.com/dotnet/sdk:8.0 dotnet build -c Release
cp src/bin/Release/net40/LampaPlayer.exe windows/
# установщик
docker run --rm -v "$PWD:/w" -w /w debian:stable-slim bash -c "apt-get -qq update && apt-get -qq install -y nsis && makensis setup.nsi"
```
