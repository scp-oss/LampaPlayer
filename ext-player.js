/*!
 * Lampa: внешний плеер на Windows (VLC, mpv, MPC-HC, MPC-BE, PotPlayer, KMPlayer) — как выбор плеера на Mac.
 * Настройки -> Плеер -> «Тип плеера (Windows)», «… для IPTV», «… для торрентов» (в начале раздела, как на Mac). Запуск идёт через ссылку lampavlc://, которую
 * регистрирует LampaPlayer-Setup.exe (один раз, без прав администратора).
 * Плагин работает только в браузере на ПК с Windows (проверка ОС по userAgent и navigator.platform);
 * на Android (в т.ч. «версия для ПК»), ТВ, Apple, Linux и в приложениях Lampa он ничего не добавляет и не перехватывает.
 */
(function () {
  'use strict';
  if (window.__lampa_ext_player) return;
  window.__lampa_ext_player = true;

  var PLAYERS = { inner: 'Встроенный', vlc: 'VLC', mpv: 'mpv', 'mpc-hc': 'Media Player Classic (MPC-HC)', 'mpc-be': 'MPC-BE', potplayer: 'PotPlayer', kmplayer: 'KMPlayer' };

  function b64(s) { return btoa(unescape(encodeURIComponent(s))).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, ''); }
  function playable(u) {
    try { if (Lampa.Torserver && Lampa.Torserver.toPlayUrl) u = Lampa.Torserver.toPlayUrl(u); } catch (e) {}
    return typeof u === 'string' && /^https?:\/\//i.test(u) ? u : null;
  }
  function launch(player, urls, title) {
    var q = ['p=' + player, 't=' + b64(title || '')];
    for (var i = 0; i < urls.length && i < 50; i++) q.push('u=' + b64(urls[i]));
    var a = document.createElement('a');
    a.href = 'lampavlc://open?' + q.join('&');
    document.body.appendChild(a); a.click(); a.remove();
    Lampa.Noty.show('Открываю в ' + PLAYERS[player] + '…');
  }

  // Только браузер на ПК с Windows. Android/ТВ/Apple/Linux и приложения Lampa — выход без изменений,
  // в т.ч. браузер Android в режиме «версия для ПК» (UA подменяется, а navigator.platform — нет).
  // Название в «Расширениях»: Лампа берёт его из списка плагинов, а при добавлении по ссылке оно пустое.
  // Плагин находит себя в списке по ссылке и вписывает название и автора (один раз, своё имя пользователя не трогает).
  function selfName() {
    try {
      Lampa.Manifest.plugins = { type: 'other', name: 'Внешний плеер Windows (LampaPlayer)', description: 'VLC, mpv, MPC, PotPlayer на ПК с Windows', author: '@scp-oss' };
    } catch (e) {}
    try {
      var list = Lampa.Plugins.get(), changed = false;
      list.forEach(function (p) {
        if (p && typeof p.url === 'string' && /ext-player\.js(\?|$)/i.test(p.url) && (!p.name || p.name === p.url)) {
          p.name = 'Внешний плеер Windows (LampaPlayer)'; p.author = '@scp-oss'; changed = true;
        }
      });
      if (changed) Lampa.Plugins.save();
    } catch (e) {}
  }

  function isWindowsPC() {
    var ua = navigator.userAgent || '';
    var plat = String((navigator.userAgentData && navigator.userAgentData.platform) || navigator.platform || '');
    if (!/Windows NT/i.test(ua) || !/^Win/i.test(plat)) return false;
    if (/Android|lampa_client|Linux|CrKey|Tizen|Web0S|webOS|SmartTV|SMART-TV|Xbox|iPhone|iPad|Macintosh/i.test(ua)) return false;
    if (navigator.userAgentData && navigator.userAgentData.mobile) return false;
    try {
      var P = Lampa.Platform;
      if (P && ((P.desktop && P.desktop()) || P.is('android') || P.is('apple') || P.is('apple_tv') || P.is('tizen') || P.is('webos') || P.is('orsay') || P.is('netcast') || (P.tv && P.tv()))) return false;
    } catch (e) {}
    return true;
  }

  function start() {
    selfName();
    if (!isWindowsPC()) return;

    // Три выбора, как на Mac: обычное видео, IPTV, торренты — в начале раздела «Плеер».
    var T = function (k, d) { try { var t = Lampa.Lang.translate(k); return t && t !== k ? t : d; } catch (e) { return d; } };
    // Lampa рисует пункты плагинов в конце раздела; после отрисовки переносим наши три наверх (по порядку).
    var NAMES = ['ext_player_win', 'ext_player_win_iptv', 'ext_player_win_torrent'];
    var els = {};
    var moveTop = function () {
      var first = els[NAMES[0]];
      if (!first || !first[0] || !first[0].parentNode) return;
      var parent = first.parent();
      for (var i = NAMES.length - 1; i >= 0; i--) {
        var el = els[NAMES[i]];
        if (el && el[0] && el[0].parentNode === parent[0]) parent.prepend(el);
      }
    };
    var renderer = function (name) {
      return function (item) {
        els[name] = item && item[0] ? item : $(item);
        setTimeout(moveTop, 0); setTimeout(moveTop, 50);
      };
    };
    try {
      Lampa.Settings.listener.follow('open', function (e) {
        if (e && e.name === 'player') { setTimeout(moveTop, 0); setTimeout(moveTop, 100); }
      });
    } catch (e) {}
    [
      ['ext_player_win', T('settings_player_type', 'Тип плеера'), T('settings_player_type_descr', 'Каким плеером воспроизводить видео')],
      ['ext_player_win_iptv', T('settings_player_iptv_type', 'Тип плеера для IPTV'), ''],
      ['ext_player_win_torrent', T('settings_player_torrent_type', 'Тип плеера для торрентов'), '']
    ].forEach(function (x) {
      Lampa.SettingsApi.addParam({
        component: 'player',
        param: { name: x[0], type: 'select', values: PLAYERS, default: 'inner' },
        field: { name: x[1] + ' (Windows)', description: (x[2] ? x[2] + '. ' : '') + 'Внешний плеер запускается через LampaPlayer-Setup.exe.' },
        onRender: renderer(x[0])
      });
    });
    var chosen = function (kind) {
      var v = Lampa.Storage.field(kind === 'iptv' ? 'ext_player_win_iptv' : kind === 'torrent' ? 'ext_player_win_torrent' : 'ext_player_win');
      return PLAYERS[v] && v !== 'inner' ? v : null;
    };

    var pending = null;
    var origPlaylist = Lampa.Player.playlist;
    Lampa.Player.playlist = function (list) {
      if (pending && Array.isArray(list)) pending.list = list;
      return origPlaylist.apply(this, arguments);
    };
    Lampa.Player.listener.follow('create', function (e) {
      var d = e && e.data;
      var player = d && isWindowsPC() && chosen(d.torrent_hash ? 'torrent' : '');
      if (!player || typeof d.url !== 'string' || /youtube\.com|youtu\.be/i.test(d.url)) return;
      var first = playable(d.url);
      if (!first) return;
      e.abort();
      pending = { first: first, title: String(d.title || d.path || '').replace(/<[^>]+>/g, '').trim(), list: Array.isArray(d.playlist) ? d.playlist : null };
      setTimeout(function () {
        var p = pending; pending = null;
        var urls = [p.first];
        if (p.list) {
          var all = p.list.map(function (x) { return x && playable(x.url); }).filter(Boolean);
          var i = all.indexOf(p.first);
          if (i >= 0) urls = all.slice(i);
        }
        launch(player, urls, p.title);
      }, 300);
    });

    // IPTV запускается отдельно (Player.iptv) и событие create не шлёт.
    var origIptv = Lampa.Player.iptv;
    Lampa.Player.iptv = function (data) {
      var player = isWindowsPC() && chosen('iptv'), u = data && playable(data.url);
      if (!player || !u) return origIptv.apply(this, arguments);
      launch(player, [u], String(data.title || data.name || '').replace(/<[^>]+>/g, '').trim());
    };
  }

  if (window.appready) start();
  else Lampa.Listener.follow('app', function (e) { if (e.type === 'ready') start(); });
})();
