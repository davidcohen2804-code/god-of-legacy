// Minesweeper Journey moved to https://davidcohen2804-code.github.io/minesweeper-journey/
// This worker replaces the old one: it clears the old cache, removes itself and reloads open pages,
// so phones that installed the game from the old address land on the redirect.
self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', e => e.waitUntil((async () => {
  for (const k of await caches.keys()) await caches.delete(k);
  await self.registration.unregister();
  for (const c of await self.clients.matchAll({type: 'window'})) c.navigate(c.url);
})()));
