const test = require('node:test');
const assert = require('node:assert/strict');
const { once } = require('node:events');

process.env.DB_FILE = ':memory:';
process.env.MERCHANT_INVITE_CODE = 'kode-mitra-uji-aman';
const app = require('./server');
const db = require('./database');

test('notifikasi hanya untuk penerima dan dibuat oleh perubahan pesanan', async t => {
  const server = app.listen(0, '127.0.0.1');
  t.after(() => { server.close(); db.close(); });
  await once(server, 'listening');
  const base = `http://127.0.0.1:${server.address().port}`;
  const register = async (email, role) => {
    const response = await fetch(base + '/api/auth/register', {
      method: 'POST', headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ name: email, email, password: 'Aman!1234', role,
        merchantCode: role === 'merchant' ? process.env.MERCHANT_INVITE_CODE : undefined }),
    });
    assert.equal(response.status, 201);
    const data = await response.json();
    return { id: data.user.id, token: data.token };
  };
  const pelanggan = await register('pelanggan@example.com', 'user');
  assert.equal((await fetch(base + '/api/auth/register', {
    method: 'POST', headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ name: 'Tanpa Kode', email: 'tanpa@example.com',
      password: 'Aman!1234', role: 'merchant' }),
  })).status, 403);
  const pelangganLain = await register('lain@example.com', 'user');
  const mitra = await register('mitra@example.com', 'merchant');
  const mitraLain = await register('mitra2@example.com', 'merchant');
  assert.equal(db.prepare('SELECT COUNT(*) AS n FROM users').get().n, 4);
  assert.match(db.prepare('SELECT password FROM users WHERE id = ?').get(pelanggan.id).password, /^scrypt:/);
  const request = (path, method, body, akun = pelanggan) => fetch(base + path, {
    method, headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${akun.token}` },
    body: body == null ? undefined : JSON.stringify(body),
  });
  const daftar = async akun => (await (await request('/api/notifikasi', 'GET', null, akun)).json());
  assert.equal((await fetch(base + '/api/notifikasi')).status, 401);
  assert.equal((await fetch(base + '/api/auth/users')).status, 404);
  assert.equal((await fetch(base + '/api/auth/login', {
    method: 'POST', headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email: 'pelanggan@example.com', password: 'salah' }),
  })).status, 401);
  assert.equal((await fetch(base + '/api/auth/login', {
    method: 'POST', headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email: 'pelanggan@example.com', password: 'Aman!1234' }),
  })).status, 200);
  assert.equal((await request('/api/auth/me', 'PATCH', {
    alamat: 'Jl. Baru 3', lokasi: 'Bandung', pinLokasiMaps: '-6.9, 107.6',
    jamAntarDefault: '17:30',
  })).status, 200);
  assert.equal((await (await request('/api/auth/me', 'GET', null)).json()).alamat, 'Jl. Baru 3');
  assert.equal(db.prepare('SELECT jam_antar_default FROM users WHERE id = ?')
    .get(pelanggan.id).jam_antar_default, '17:30');
  assert.equal((await request('/api/kapasitas', 'PATCH', { kapasitasHarianKg: 50 })).status, 403);
  assert.equal((await request('/api/pesanan', 'GET', null, pelanggan)).status, 200);

  const dibuat = await request('/api/pesanan', 'POST', {
    userId: mitra.id, namaPelanggan: 'Dina', alamat: 'Jl. Sukabirus', jarakKm: 1,
    layanan: { nama: 'Cuci', hargaPerKg: 8000, estimasi: '2 hari' }, beratKg: 2,
    tanggalJemput: '2026-12-26', jamJemput: '08:00', jamAntar: '16:00',
  });
  assert.equal(dibuat.status, 201);
  assert.equal((await request('/api/pesanan', 'POST', {
    namaPelanggan: 'Tidak sah', alamat: 'X', jarakKm: 1,
    layanan: { nama: 'Cuci', hargaPerKg: 8000 }, beratKg: 2,
    tanggalJemput: '2026-12-26', jamJemput: '08:00', jamAntar: '16:00',
  }, mitra)).status, 403);
  assert.equal((await request('/api/pesanan', 'GET', null, mitra)).status, 200);
  assert.equal((await request('/api/pesanan', 'GET', null, pelanggan)).status, 200);
  const { id } = await dibuat.json();
  assert.equal((await (await request('/api/pesanan', 'GET', null, pelangganLain)).json()).length, 0);
  assert.equal((await request(`/api/pesanan/${id}`, 'GET', null, pelangganLain)).status, 403);
  assert.equal((await (await request(`/api/notifikasi?userId=${mitra.id}`, 'GET')).json())[0].userId, pelanggan.id);
  assert.equal((await daftar(mitra))[0].tipe, 'pesananBaru');
  assert.equal((await daftar(mitraLain))[0].tipe, 'pesananBaru');
  assert.equal((await daftar(pelanggan))[0].judul, 'Pesanan Terkirim');

  assert.equal((await request(`/api/pesanan/${id}/status`, 'PATCH', { status: 'diterima' }, mitra)).status, 200);
  assert.equal((await request(`/api/pesanan/${id}/berat-akhir`, 'PATCH', { beratAkhirKg: 2.5 }, mitra)).status, 200);
  for (const status of ['dijemput', 'sedangDikerjakan', 'siapDiantar', 'selesai']) {
    assert.equal((await request(`/api/pesanan/${id}/status`, 'PATCH', { status }, mitra)).status, 200);
  }
  const milikPelanggan = await daftar(pelanggan);
  assert.equal(milikPelanggan.length, 7);
  assert.equal(milikPelanggan[0].judul, `Pesanan #${id} Selesai`);
  assert.equal((await daftar(mitra)).length, 1);
  assert.equal((await daftar(mitraLain)).length, 1);

  const idNotif = milikPelanggan[0].id;
  assert.equal((await request(`/api/notifikasi/${idNotif}/dibaca`, 'PATCH', null, mitra)).status, 404);
  assert.equal((await request(`/api/notifikasi/${idNotif}/dibaca`, 'PATCH', null, pelanggan)).status, 200);
  assert.equal((await daftar(pelanggan))[0].dibaca, true);
  assert.equal((await request('/api/notifikasi/dibaca-semua', 'PATCH', null, pelanggan)).status, 200);
  assert.ok((await daftar(pelanggan)).every(item => item.dibaca));
  assert.equal((await daftar(mitra))[0].dibaca, false);
  assert.equal((await request('/api/auth/logout', 'POST')).status, 200);
  assert.equal((await request('/api/notifikasi', 'GET')).status, 401);
});
