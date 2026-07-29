// Minimal service worker for PWA install support (Add to Home Screen)
const CACHE_NAME = 'hrms-v1';

self.addEventListener('install', (event) => {
  self.skipWaiting();
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys().then((keys) =>
      Promise.all(keys.filter((k) => k !== CACHE_NAME).map((k) => caches.delete(k)))
    )
  );
  self.clients.claim();
});

self.addEventListener('fetch', (event) => {
  // Network-first: always try network, no offline cache for dynamic app
  event.respondWith(fetch(event.request).catch(() => caches.match(event.request)));
});
