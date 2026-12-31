// 한 번 받은 게임은 저장해 두고 인터넷 없이도 연다. vc2c816d77c은 web/build.py가 채운다
const VERSION = 'vc2c816d77c';
const NAME = 'neeyu-' + VERSION;
self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', (e) => e.waitUntil((async () => {
	for (const key of await caches.keys()) if (key.startsWith('neeyu-') && key !== NAME) await caches.delete(key);
	await self.clients.claim();
	const cache = await caches.open(NAME); // 첫 방문에서 페이지가 이미 받은 것도 저장한다. 브라우저가 갖고 있으면 다시 내려받지 않는다
	for (const file of ["./", "vc2c816d77c/neeyu.audio.position.worklet.js", "vc2c816d77c/neeyu.audio.worklet.js", "vc2c816d77c/neeyu.js", "vc2c816d77c/neeyu.pck", "vc2c816d77c/neeyu.wasm", "paper.jpg", "logo.webp", "manifest.webmanifest", "icon-192.png"]) if (!(await cache.match(file))) await cache.add(file).catch(() => {});
})()));
self.addEventListener('fetch', (e) => {
	const url = new URL(e.request.url);
	if (e.request.method !== 'GET' || url.origin !== location.origin) return;
	e.respondWith((async () => {
		const cache = await caches.open(NAME);
		const kept = await cache.match(e.request, { ignoreSearch: true });
		if (url.pathname.includes('/' + VERSION + '/') && kept) return kept; // 게임 파일은 판마다 폴더가 달라서 저장한 것을 바로 쓴다
		try {
			const got = await fetch(e.request);
			if (got.ok) e.waitUntil(cache.put(e.request, got.clone()));
			return got;
		} catch (err) {
			return kept || (e.request.mode === 'navigate' ? cache.match('./') : undefined) || Response.error();
		}
	})());
});
