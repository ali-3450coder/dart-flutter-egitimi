const assert = require('node:assert/strict');
const { mkdtemp, writeFile, rm } = require('node:fs/promises');
const { tmpdir } = require('node:os');
const path = require('node:path');
const test = require('node:test');
const { createHost } = require('./host.cjs');

test('Wasm medya türü ve eksik dosya durumu', async () => {
  const root = await mkdtemp(path.join(tmpdir(), 'f18-m06-'));
  const server = createHost(root);
  try {
    await writeFile(path.join(root, 'ornek.wasm'), Buffer.from([0]));
    await new Promise((resolve, reject) => {
      server.once('error', reject);
      server.listen(0, '127.0.0.1', resolve);
    });
    const base = 'http://127.0.0.1:' + server.address().port;
    const supplied = await fetch(base + '/ornek.wasm');
    assert.equal(supplied.status, 200);
    await supplied.arrayBuffer();
    assert.equal((await fetch(base + '/eksik.wasm')).status, 404);
    assert.equal(supplied.headers.get('content-type'), 'application/wasm');
  } finally {
    if (server.listening) await new Promise(resolve => server.close(resolve));
    await rm(root, { recursive: true, force: true });
  }
});
