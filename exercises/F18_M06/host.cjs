const fs = require('node:fs/promises');
const http = require('node:http');
const path = require('node:path');

const mime = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.json': 'application/json',
  // Wasm için medya türünü ekle.
};

function createHost(root) {
  root = path.resolve(root);
  return http.createServer(async (request, response) => {
    const { pathname } = new URL(request.url, 'http://127.0.0.1');
    const file = path.resolve(root, pathname === '/' ? 'index.html' : '.' + pathname);
    if (!file.startsWith(root + path.sep)) return response.writeHead(404).end();
    try {
      const data = await fs.readFile(file);
      const type = mime[path.extname(file)] || 'application/octet-stream';
      response.writeHead(200, {
        'Content-Type': type,
        'Content-Length': data.length,
        'Cache-Control': 'no-store',
      }).end(data);
    } catch (error) {
      const missing = error.code === 'ENOENT' || error.code === 'EISDIR' || error.code === 'ENOTDIR';
      response.writeHead(missing ? 404 : 500).end();
    }
  });
}

if (require.main === module) {
  const root = process.argv[2] || 'build/js';
  createHost(root).listen(8080, '127.0.0.1', () => {
    console.log('http://127.0.0.1:8080');
  });
}

module.exports = { createHost };
