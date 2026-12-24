const test = require('node:test');
const assert = require('node:assert/strict');
const { once } = require('node:events');

process.env.DB_FILE = ':memory:';
const app = require('./server');
const db = require('./database');

test('Katalog dan detail membaca data mitra dari SQLite', async t => {
  assert.equal(db.prepare('SELECT COUNT(*) AS n FROM laundry').get().n, 0);
  db.prepare('INSERT INTO laundry (id, nama, lokasi, jam_operasional) VALUES (1, ?, ?, ?)')
    .run('Laundry Uji', 'Bandung', '08.00 - 20.00');
  db.prepare('INSERT INTO layanan_laundry (id, laundry_id, nama, harga_per_kg, estimasi) VALUES (1, 1, ?, 7000, ?)')
    .run('Cuci Kiloan', '2 hari');
  const server = app.listen(0, '127.0.0.1');
  t.after(() => { server.close(); db.close(); });
  await once(server, 'listening');
  const url = 'http://127.0.0.1:' + server.address().port + '/api/laundry';
  const response = await fetch(url);
  assert.equal(response.status, 200);
  const [mitra] = await response.json();
  assert.equal(mitra.layanan[0].harga, 'Rp7.000/kg');
  assert.ok(mitra.lokasi && mitra.jam_operasional);
  db.prepare('UPDATE laundry SET latitude = ?, longitude = ? WHERE id = ?').run(-6.9, 107.6, mitra.id);
  const detail = await fetch(url + '/' + mitra.id);
  assert.equal(detail.status, 200);
  assert.deepEqual(await detail.json(), {...mitra, latitude: -6.9, longitude: 107.6});
  for (const id of ['999999', '0', '1e0', 'abc']) {
    assert.equal((await fetch(url + '/' + id)).status, 404);
  }
});
