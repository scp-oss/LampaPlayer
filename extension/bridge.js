// Изолированный мир: передаёт настройки странице через атрибуты <html>.
const root = document.documentElement;
const apply = (s) => { root.setAttribute('data-lampa-vlc', s.enabled ? '1' : '0'); root.setAttribute('data-lampa-player', s.player); };
chrome.storage.sync.get({ enabled: true, player: 'vlc' }, apply);
chrome.storage.onChanged.addListener(() => chrome.storage.sync.get({ enabled: true, player: 'vlc' }, apply));
