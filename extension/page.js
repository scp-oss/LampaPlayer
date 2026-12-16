// Мир страницы Lampa: перехватывает запуск встроенного плеера и отдаёт видео внешнему плееру
// через ссылку lampavlc:// (её обрабатывает install.cmd на Windows).
(function () {
  // Если в Lampa стоит плагин ext-player.js — он главный, расширение молчит.
  const enabled = () => document.documentElement.getAttribute('data-lampa-vlc') !== '0' && !document.documentElement.hasAttribute('data-lampa-ext-player-plugin');
  const b64 = (s) => btoa(unescape(encodeURIComponent(s))).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
  const playable = (u) => {
    try { if (window.Lampa && Lampa.Torserver && Lampa.Torserver.toPlayUrl) u = Lampa.Torserver.toPlayUrl(u); } catch (e) {}
    return typeof u === 'string' && /^https?:\/\//i.test(u) ? u : null;
  };
  const isTube = (u) => /youtube\.com|youtu\.be/i.test(u || '');

  function launch(items, title) {
    // Ссылка: lampavlc://open?t=<название>&u=<url1>&u=<url2>... (base64url, чтобы браузер не портил адреса)
    const player = (document.documentElement.getAttribute('data-lampa-player') || 'vlc').replace(/[^a-z-]/g, '');
    const q = ['p=' + player, 't=' + b64(title || '')].concat(items.slice(0, 50).map((u) => 'u=' + b64(u))).join('&');
    const a = document.createElement('a');
    a.href = 'lampavlc://open?' + q;
    document.body.appendChild(a); a.click(); a.remove();
    if (window.Lampa && Lampa.Noty) Lampa.Noty.show('Открываю во внешнем плеере…');
  }

  function hook() {
    if (!window.Lampa || !Lampa.Player || !Lampa.Player.listener) return false;
    let pending = null;
    // Lampa после play() часто зовёт playlist(): ловим его, чтобы отдать VLC весь сезон.
    const origPlaylist = Lampa.Player.playlist;
    Lampa.Player.playlist = function (list) {
      if (pending && Array.isArray(list)) pending.list = list;
      return origPlaylist.apply(this, arguments);
    };
    Lampa.Player.listener.follow('create', (e) => {
      const d = e && e.data;
      if (!enabled() || !d || isTube(d.url) || typeof d.url !== 'string') return;
      const first = playable(d.url);
      if (!first) return;
      e.abort();
      pending = { first, title: (d.title || d.path || '').replace(/<[^>]+>/g, '').trim(), list: Array.isArray(d.playlist) ? d.playlist : null };
      setTimeout(() => {
        const p = pending; pending = null;
        let urls = [p.first];
        if (p.list) {
          const all = p.list.map((x) => x && playable(x.url)).filter(Boolean);
          const i = all.indexOf(p.first);
          if (i >= 0) urls = all.slice(i);            // с текущей серии и дальше
        }
        launch(urls, p.title);
      }, 300);
    });
    console.log('[Lampa→VLC] подключено');
    return true;
  }
  if (!hook()) { const t = setInterval(() => { if (hook()) clearInterval(t); }, 500); setTimeout(() => clearInterval(t), 60000); }
})();
