'use strict';

// Lets the app open without internet. Flutter's own service worker no longer
// does this. Cards are saved separately, by lib/data/saved_content.dart.

const CACHE = 'articulately-app';

// Fonts and the CanvasKit renderer. Their URLs change with every version.
const VERSIONED_HOSTS = ['www.gstatic.com', 'fonts.gstatic.com'];

self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', (event) =>
  event.waitUntil(self.clients.claim())
);

self.addEventListener('fetch', (event) => {
  const { request } = event;
  const url = new URL(request.url);
  if (request.method !== 'GET') return;

  if (VERSIONED_HOSTS.includes(url.hostname)) {
    event.respondWith(savedFirst(request));
  } else if (url.origin === self.location.origin) {
    // Every page address loads the same index.html.
    const key = request.mode === 'navigate' ? self.registration.scope : request;
    event.respondWith(networkFirst(request, key));
  }
});

// The first visit loads its files before this worker is running, so the page
// sends their addresses here to be saved. See index.html.
self.addEventListener('message', (event) => {
  event.waitUntil(Promise.allSettled(event.data.map(save)));
});

async function save(address) {
  const url = new URL(address);
  if (
    url.origin !== self.location.origin &&
    !VERSIONED_HOSTS.includes(url.hostname)
  ) {
    return;
  }
  const cache = await caches.open(CACHE);
  if (await cache.match(address)) return;
  const response = await fetch(address);
  if (response.ok) await cache.put(address, response);
}

// Newest version when online, saved version when offline.
async function networkFirst(request, key) {
  const cache = await caches.open(CACHE);
  try {
    const response = await fetch(request);
    if (response.ok) await cache.put(key, response.clone());
    return response;
  } catch (error) {
    const saved = await cache.match(key);
    if (saved) return saved;
    throw error;
  }
}

async function savedFirst(request) {
  const cache = await caches.open(CACHE);
  const saved = await cache.match(request);
  if (saved) return saved;
  const response = await fetch(request);
  if (response.ok) await cache.put(request, response.clone());
  return response;
}
