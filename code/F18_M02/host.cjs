// Yerel Flutter derlemesini sunar. Uygulama yolları ve dosyalar ayrı işlenir.
const http = require('node:http');
const fs = require('node:fs/promises');
const path = require('node:path');

const mime = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript',
  '.json': 'application/json',
  '.wasm': 'application/wasm',
};
const appPath = pathname => pathname === '/' || pathname === '/yardim' ||
  /^\/ders\/[0-9]+$/.test(pathname);

function createHost(root, fallback) {
  return http.createServer(async (request, response) => {
    const { pathname } = new URL(request.url, 'http://localhost');
    if (!['GET', 'HEAD'].includes(request.method)) {
      return response.writeHead(405, { Allow: 'GET, HEAD' }).end();
    }
    const acceptsHtml = (request.headers.accept || '').includes('text/html');
    const entry = pathname === '/' || (fallback && acceptsHtml && appPath(pathname));
    const file = path.resolve(root, entry ? 'index.html' : '.' + pathname);
    if (!file.startsWith(root + path.sep)) return response.writeHead(404).end();
    try {
      const data = await fs.readFile(file);
      response.writeHead(200, {
        'Content-Type': mime[path.extname(file)] || 'application/octet-stream',
        'Cache-Control': 'no-store',
      }).end(request.method === 'HEAD' ? undefined : data);
    } catch (error) {
      if (!['ENOENT', 'EISDIR', 'ENOTDIR'].includes(error.code)) {
        return response.writeHead(500).end();
      }
      response.writeHead(404, { 'Content-Type': 'text/plain; charset=utf-8' });
      response.end(request.method === 'HEAD' ? undefined : 'Dosya bulunamadi');
    }
  });
}

module.exports = { createHost };

if (require.main === module) {
  const root = path.resolve(process.argv[2] || 'build/js');
  const fallback = !process.argv.includes('--no-fallback');
  createHost(root, fallback).listen(8081, '127.0.0.1', () => {
    console.log('http://127.0.0.1:8081/');
  });
}
