Lampa -> внешний плеер 1.6 (Windows). Видео из lampa.mx открывается в mpv, VLC, MPC-HC, MPC-BE, PotPlayer или KMPlayer.

УСТАНОВКА
 1) LampaPlayer-Setup (без прав администратора): регистрирует ссылки lampavlc:// и, если отметить, ставит плеер.
    mpv ставится сам в %LOCALAPPDATA%\Programs\mpv, сразу с настройками HDR (portable_config\mpv.conf:
    на HDR-мониторе с включённым HDR в Windows — HDR, на обычном — тонмаппинг); VLC, MPC-HC, MPC-BE, PotPlayer — официальным установщиком
    (Windows спросит права администратора); для KMPlayer откроется страница загрузки.
 2) Lampa -> Настройки -> Расширения -> Добавить плагин -> https://scp-oss.github.io/LampaPlayer/ext-player.js
 3) Lampa -> Настройки -> Плеер -> «Тип плеера (Windows)» (и для IPTV, торрентов) -> выбрать плеер.
 При первом видео браузер спросит «Открыть приложение Lampa Player?» -> «Открыть».
 На https://lampa.mx можно отметить «Всегда разрешать» (на http такой галочки нет).

ЕСЛИ ПЛЕЕР НЕ НАЙДЕН: создайте %LOCALAPPDATA%\LampaPlayer\players.txt со строкой вида
 mpv=D:\Apps\mpv\mpv.exe      (имена: vlc, mpv, mpc-hc, mpc-be, potplayer, kmplayer)

ЧТО ДЕЛАЕТ: фильм/серия -> выбранный плеер (у VLC и mpv с названием; у сериала следующие серии в очереди/плейлисте,
у KMPlayer только текущая). Трейлеры YouTube — во встроенном плеере. Принимаются только ссылки http(s);
путь к программе ссылкой не передаётся, плеер выбирается только из списка.

СКАЧАТЬ ПЛЕЕРЫ ВРУЧНУЮ (официальные страницы):
 mpv        https://github.com/shinchiro/mpv-winbuild-cmake/releases/latest
 vlc        https://www.videolan.org/vlc/download-windows.html
 mpc-hc     https://github.com/clsid2/mpc-hc/releases/latest
 mpc-be     https://github.com/Aleksoid1978/MPC-BE/releases/latest
 potplayer  https://potplayer.tv/
 kmplayer   https://www.kmplayer.com/home

УДАЛЕНИЕ: Параметры -> Приложения -> «Lampa → внешний плеер», или Пуск -> Lampa Player -> «Удалить Lampa Player».
 mpv, поставленный установщиком, удаляется вместе с ним. Плагин удалите в Lampa: Настройки -> Расширения.
