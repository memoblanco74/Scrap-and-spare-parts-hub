// Service Worker بسيط لدعم تثبيت التطبيق (PWA) — بدون كاش قوي، بس عشان معايير الـ installability
const CACHE_NAME = 'scrap-hub-cache-v1';
const APP_SHELL = ['./', './index.html'];

self.addEventListener('install', (event) => {
  self.skipWaiting();
  event.waitUntil(
    caches.open(CACHE_NAME).then((cache) => cache.addAll(APP_SHELL).catch(() => {}))
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys().then((keys) =>
      Promise.all(keys.filter((k) => k !== CACHE_NAME).map((k) => caches.delete(k)))
    )
  );
  self.clients.claim();
});

// Network-first: يحاول ياخد أحدث نسخة من النت، ولو النت مقطوع يرجع للكاش (لو موجود)
self.addEventListener('fetch', (event) => {
  if (event.request.method !== 'GET') return;
  const sameOrigin = new URL(event.request.url).origin === self.location.origin;
  const req = sameOrigin ? new Request(event.request.url, { cache: 'no-cache', credentials: 'same-origin' }) : event.request;
  event.respondWith(
    fetch(req)
      .then((response) => {
        const clone = response.clone();
        caches.open(CACHE_NAME).then((cache) => cache.put(event.request, clone).catch(() => {}));
        return response;
      })
      .catch(() => caches.match(event.request))
  );
});

self.addEventListener('push', (event) => {
  let d = {};
  try { d = event.data ? event.data.json() : {}; } catch (e) { d = { body: event.data ? event.data.text() : '' }; }
  const GROUP = 'scrap-hub-group';
  const badge = new URL('badge-laptop.png?v=3', self.registration.scope).href;
  const icon = d.icon || 'https://auurmvfaqkxaxowxoqkl.supabase.co/storage/v1/object/public/images/laptop-screen.png?v=2';
  const item = { tag: d.tag || '', title: d.title || 'New log', body: d.body || '' };
  event.waitUntil(self.registration.getNotifications({ tag: GROUP }).then((existing) => {
    let items = [item];
    if (existing && existing.length) {
      const prev = (existing[0].data && existing[0].data.items) || [];
      items = [item].concat(prev.filter((p) => !(item.tag && p.tag === item.tag))).slice(0, 20);
      existing.forEach((n) => n.close());
    }
    const count = items.length;
    const title = count > 1 ? 'Scrap Hub - ' + count + ' new notifications' : item.title;
    const body = count > 1 ? items.slice(0, 6).map((p) => p.title + (p.body ? ' - ' + p.body : '')).join('\n') : item.body;
    return self.registration.showNotification(title, {
      body,
      icon,
      badge,
      tag: GROUP,
      renotify: true,
      data: { url: d.url || './', items }
    });
  }));
});

self.addEventListener('notificationclick', (event) => {
  event.notification.close();
  const target = new URL((event.notification.data && event.notification.data.url) || './', self.registration.scope).href;
  event.waitUntil(clients.matchAll({ type: 'window', includeUncontrolled: true }).then((list) => {
    for (const c of list) { if ('focus' in c) return c.focus(); }
    return clients.openWindow(target);
  }));
});
