Lampa -> внешний плеер 1.4 (Windows). Видео из lampa.mx открывается в VLC, mpv, MPC-HC, MPC-BE, PotPlayer или KMPlayer.

САМЫЙ ПРОСТОЙ ПУТЬ — ПЛАГИН LAMPA (без режима разработчика):
 1) LampaPlayer-Setup (регистрирует запуск плееров);
 2) Lampa -> Настройки -> Расширения -> Добавить плагин -> https://cdn.jsdelivr.net/gh/scp-oss/LampaPlayer@main/lampa-plugin/ext-player.js
 3) Lampa -> Настройки -> Плеер -> «Внешний плеер (Windows)» -> выбрать плеер.
 Если стоят и плагин, и расширение — работает плагин, расширение молчит.

УСТАНОВКА С РАСШИРЕНИЕМ (запасной вариант): LampaPlayer-Setup-1.4.2.exe (без прав администратора). Отметьте браузеры — после установки в них откроется
 страница расширений, путь к папке расширения будет в буфере обмена. Дальше в каждом браузере:
 chrome://extensions (Edge: edge://extensions, Яндекс: browser://extensions) -> «Режим разработчика»
 -> «Загрузить распакованное» -> папка %LOCALAPPDATA%\LampaVLC\extension
 Значок расширения -> галочка и выбор плеера. При первом видео браузер спросит «Открыть приложение?» -> «Всегда разрешать».

ЕСЛИ ПЛЕЕР НЕ НАЙДЕН: создайте %LOCALAPPDATA%\LampaVLC\players.txt со строкой вида
 mpv=D:\Apps\mpv\mpv.exe      (имена: vlc, mpv, mpc-hc, mpc-be, potplayer, kmplayer)

ЧТО ДЕЛАЕТ: фильм/серия -> выбранный плеер (у VLC и mpv с названием; у сериала следующие серии в очереди/плейлисте,
у KMPlayer только текущая). Трейлеры YouTube — во встроенном плеере. Принимаются только ссылки http(s);
путь к программе ссылкой не передаётся, плеер выбирается только из списка.
СКАЧАТЬ ПЛЕЕРЫ (официальные страницы, всегда последняя версия):
 vlc        https://www.videolan.org/vlc/download-windows.html
 mpv        https://github.com/shinchiro/mpv-winbuild-cmake/releases/latest
 mpc-hc     https://github.com/clsid2/mpc-hc/releases/latest
 mpc-be     https://github.com/Aleksoid1978/MPC-BE/releases/latest
 potplayer  https://potplayer.tv/
 kmplayer   https://www.kmplayer.com/home
 mpv — архив .7z без установщика: распакуйте в C:\mpv или %LOCALAPPDATA%\Programs\mpv.

PowerDVD не поддерживается: сетевые потоки он почти не открывает.

УДАЛЕНИЕ: Параметры -> Приложения -> «Lampa → внешний плеер» (или Пуск -> Lampa Player -> Удалить),
затем удалить расширение на странице расширений браузера.
Зеркало Lampa вместо lampa.mx: допишите адрес в extension\manifest.json в оба "matches" и перезагрузите расширение.
