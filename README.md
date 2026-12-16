# LampaPlayer — Lampa → внешний плеер (Windows)

Видео из [Lampa](https://lampa.mx) в браузере на Windows открывается в **VLC, mpv, MPC-HC, MPC-BE, PotPlayer или KMPlayer**
вместо встроенного плеера. У VLC и mpv — с названием, у сериала следующие серии в очереди.

## Установка

1. Скачайте и запустите **LampaPlayer-Setup** со страницы [Releases](https://github.com/scp-oss/LampaPlayer/releases/latest)
   (права администратора не нужны; регистрирует ссылки `lampavlc://` для текущего пользователя).
2. Lampa → Настройки → Расширения → Добавить плагин:
   ```
   https://scp-oss.github.io/LampaPlayer/ext-player.js
   ```
3. Lampa → Настройки → Плеер → «Внешний плеер (Windows)» → выбрать плеер (отдельно для видео, IPTV и торрентов).

При первом видео браузер спросит «Открыть приложение?» — «Всегда разрешать».

**Запасной вариант — расширение браузера** (Chrome/Edge/Яндекс): страница расширений → «Режим разработчика» →
«Загрузить распакованное» → `%LOCALAPPDATA%\LampaVLC\extension`. Если стоят и плагин, и расширение — работает плагин.

Плеер не нашёлся автоматически — создайте `%LOCALAPPDATA%\LampaVLC\players.txt` со строкой вида
`mpv=D:\Apps\mpv\mpv.exe` (имена: vlc, mpv, mpc-hc, mpc-be, potplayer, kmplayer).

## Состав

| Путь | |
|---|---|
| `ext-player.js` | плагин Lampa (GitHub Pages; копия в `lampa-plugin/`) |
| `extension/` | расширение браузера (MV3) |
| `windows/LampaPlayer.exe` (исходник `src/`) | обработчик `lampavlc://` (в окне браузера — «Lampa Player»); `/register`, `/uninstall` |
| `windows/open.ps1` | запуск плеера: принимает только http(s)-ссылки, плеер — только из списка |
| `windows/install.cmd`, `uninstall.cmd` | установка без установщика |
| `setup.nsi` | установщик NSIS |
| `README_RU.txt` | подробная инструкция (кладётся в установщик) |

## Сборка установщика

```
docker run --rm -v "$PWD:/w" -w /w debian:stable-slim bash -c "apt-get -qq update && apt-get -qq install -y nsis && makensis setup.nsi"
```

## Удаление

Любой способ:
- Параметры → Приложения → «Lampa → внешний плеер» → Удалить;
- Пуск → Lampa Player → «Удалить Lampa Player»;
- `%LOCALAPPDATA%\LampaVLC\LampaPlayer.exe /uninstall` или `windows\uninstall.cmd`.

Затем удалите плагин в Lampa (Настройки → Расширения) или расширение в браузере.
