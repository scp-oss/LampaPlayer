const box = document.getElementById('on'), sel = document.getElementById('player');
chrome.storage.sync.get({ enabled: true, player: 'vlc' }, (s) => { box.checked = s.enabled; sel.value = s.player; });
box.addEventListener('change', () => chrome.storage.sync.set({ enabled: box.checked }));
sel.addEventListener('change', () => chrome.storage.sync.set({ player: sel.value }));
