// Yalnız loopback üzerinde sabit ve sentetik yanıtlar sunar.
const http = require('node:http');
const fs = require('node:fs/promises');
const path = require('node:path');

const mime = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript',
  '.json': 'application/json',
  '.wasm': 'application/wasm',
};
const originOf = server => 'http://127.0.0.1:' + server.address().port;

async function startFixture(root, appPort = 0) {
  const requests = [];
  let blockedRequests = 0;
  const blocked = http.createServer((_request, response) => {
    blockedRequests++;
    response.writeHead(200).end('Demo');
  });
  const api = http.createServer((request, response) => {
    const { pathname } = new URL(request.url, 'http://localhost');
    const origin = request.headers.origin;
    const cookie = (request.headers.cookie || '').split('; ').includes('fixture=ready');
    const allowed = pathname !== '/cors' && origin === originOf(app);
    requests.push({ pathname, expectedOrigin: origin === originOf(app), cookie, allowed });
    response.setHeader('Content-Type', 'text/plain; charset=utf-8');
    response.setHeader('Cache-Control', 'no-store');
    response.setHeader('Vary', 'Origin');
    if (allowed) {
      response.setHeader('Access-Control-Allow-Origin', originOf(app));
      response.setHeader('Access-Control-Allow-Credentials', 'true');
    }
    if (pathname === '/demo/set' && allowed) {
      response.setHeader('Set-Cookie', 'fixture=ready; Path=/demo; HttpOnly; SameSite=Strict');
      return response.end('Demo hazir');
    }
    if (pathname === '/demo/check') return response.end(cookie ? 'Cerez geldi' : 'Cerez gelmedi');
    if (pathname === '/allow' || pathname === '/cors') return response.end('Demo veri');
    response.writeHead(404).end();
  });
  const app = http.createServer(async (request, response) => {
    const { pathname } = new URL(request.url, 'http://localhost');
    if (pathname === '/fixture-config.json') {
      return response.writeHead(200, { 'Content-Type': 'application/json' }).end(
        JSON.stringify({ api: originOf(api), blocked: originOf(blocked) }),
      );
    }
    const file = path.resolve(root, pathname === '/' ? 'index.html' : '.' + pathname);
    if (!file.startsWith(root + path.sep)) return response.writeHead(404).end();
    try {
      const data = await fs.readFile(file);
      response.writeHead(200, {
        'Content-Type': mime[path.extname(file)] || 'application/octet-stream',
        'Cache-Control': 'no-store',
        'Content-Security-Policy': [
          "default-src 'self'",
          "script-src 'self' 'wasm-unsafe-eval'",
          "style-src 'self' 'unsafe-inline'",
          "img-src 'self' data: blob:",
          "worker-src 'self' blob:",
          "connect-src 'self' " + originOf(api),
          "object-src 'none'",
          "base-uri 'self'",
          "frame-ancestors 'none'",
        ].join('; '),
      }).end(data);
    } catch {
      response.writeHead(404).end();
    }
  });
  const servers = [blocked, api, app];
  async function close() {
    for (const server of servers) {
      if (server.listening) await new Promise(resolve => server.close(resolve));
    }
  }
  try {
    for (const server of servers) {
      await new Promise((resolve, reject) => {
        server.once('error', reject);
        server.listen(server === app ? appPort : 0, '127.0.0.1', resolve);
      });
    }
    return {
      app: originOf(app), blocked: originOf(blocked), requests,
      blockedCount: () => blockedRequests, close,
    };
  } catch (error) {
    await close();
    throw error;
  }
}

module.exports = { startFixture };

if (require.main === module) {
  startFixture(path.resolve(process.argv[2] || 'build/js'), 8081)
    .then(fixture => console.log(fixture.app + '/'))
    .catch(error => {
      console.error(error);
      process.exitCode = 1;
    });
}
