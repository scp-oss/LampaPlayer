/*!
 * Lampa: внешний плеер на Windows (VLC, mpv, MPC-HC, MPC-BE, PotPlayer, KMPlayer) — как выбор плеера на Mac.
 * Настройки -> Плеер -> «Тип плеера (Windows)», «… для IPTV», «… для торрентов» (в начале раздела, как на Mac). Запуск идёт через ссылку lampavlc://, которую
 * регистрирует LampaPlayer-Setup.exe (один раз, без прав администратора).
 * Плагин работает только в браузере на Windows; в приложениях Lampa (Android, Apple, NW) ничего не меняет.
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

  function start() {
    var windows = /Windows/i.test(navigator.userAgent);
    var nativeApp = Lampa.Platform && (Lampa.Platform.desktop && Lampa.Platform.desktop() || Lampa.Platform.is('android') || Lampa.Platform.is('apple') || Lampa.Platform.is('apple_tv'));
    if (!windows || nativeApp) return;
    document.documentElement.setAttribute('data-lampa-ext-player-plugin', '1'); // расширение «Lampa → плеер» уступает плагину

    // Три выбора, как на Mac: обычное видео, IPTV, торренты — в начале раздела «Плеер».
    var T = function (k, d) { try { var t = Lampa.Lang.translate(k); return t && t !== k ? t : d; } catch (e) { return d; } };
    var anchor = null;
    var placeTop = function (item) {
      var el = item && item[0] ? item : $(item);
      if (anchor && anchor[0] && anchor[0].isConnected && anchor.parent()[0] === el.parent()[0]) anchor.after(el);
      else el.parent().prepend(el);
      anchor = el;
    };
    [
      ['ext_player_win', T('settings_player_type', 'Тип плеера'), T('settings_player_type_descr', 'Каким плеером воспроизводить видео')],
      ['ext_player_win_iptv', T('settings_player_iptv_type', 'Тип плеера для IPTV'), ''],
      ['ext_player_win_torrent', T('settings_player_torrent_type', 'Тип плеера для торрентов'), '']
    ].forEach(function (x) {
      Lampa.SettingsApi.addParam({
        component: 'player',
        param: { name: x[0], type: 'select', values: PLAYERS, default: 'inner' },
        field: { name: x[1] + ' (Windows)', description: (x[2] ? x[2] + '. ' : '') + 'Внешний плеер запускается через LampaPlayer-Setup.exe.' },
        onRender: placeTop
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
      var player = d && chosen(d.torrent_hash ? 'torrent' : '');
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
      var player = chosen('iptv'), u = data && playable(data.url);
      if (!player || !u) return origIptv.apply(this, arguments);
      launch(player, [u], String(data.title || data.name || '').replace(/<[^>]+>/g, '').trim());
    };
  }

  if (window.appready) start();
  else Lampa.Listener.follow('app', function (e) { if (e.type === 'ready') start(); });
})();
