const express = require('express');
const db = require('./database');

const PORT = process.env.PORT || 3000;
const TARIF_ANTAR_JEMPUT_PER_KM = 2000;
const DAFTAR_STATUS = ['menungguKonfirmasi', 'diterima', 'ditolak'];

const app = express();

function jam() {
  return new Date().toLocaleTimeString('id-ID', { hour12: false });
}

function rupiah(angka) {
  return 'Rp' + angka.toLocaleString('id-ID');
}

function catat(pesan) {
  console.log(`[${jam()}] ${pesan}`);
}

app.use((req, res, next) => {
  const mulai = Date.now();
  res.on('finish', () => {
    const lama = Date.now() - mulai;
    const tanda = res.statusCode >= 400 ? 'GAGAL' : 'OK';
    catat(
      `${tanda} ${req.method} ${req.originalUrl} -> ${res.statusCode} (${lama}ms)`
    );
  });
  next();
});

app.use(express.json());

app.use((req, res, next) => {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, POST, PATCH, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization');
  if (req.method === 'OPTIONS') {
    return res.sendStatus(204);
  }
  next();
});

function keJson(baris) {
  return {
    id: baris.id,
    namaPelanggan: baris.nama_pelanggan,
    alamat: baris.alamat,
    jarakKm: baris.jarak_km,
    layanan: {
      nama: baris.layanan,
      deskripsi: baris.deskripsi_layanan,
      estimasi: baris.estimasi_layanan,
      hargaPerKg: baris.harga_per_kg,
    },
    beratKg: baris.berat_kg,
    catatan: baris.catatan,
    tanggalJemput: baris.tanggal_jemput,
    jamJemput: baris.jam_jemput,
    jamAntar: baris.jam_antar,
    biayaLayanan: baris.biaya_layanan,
    biayaAntarJemput: baris.biaya_antar_jemput,
    totalHarga: baris.total_harga,
    status: baris.status,
    alasanTolak: baris.alasan_tolak,
    dibuatPada: baris.dibuat_pada,
  };
}

function userKeJson(baris) {
  if (!baris) return null;
  return {
    id: baris.id,
    name: baris.name,
    email: baris.email,
    role: baris.role,
    noHp: baris.no_hp || '',
    alamat: baris.alamat || '',
    lokasi: baris.lokasi || '',
    pinLokasiMaps: baris.pin_lokasi_maps || '',
    provinsi: baris.provinsi || '',
    kota: baris.kota || '',
    kecamatan: baris.kecamatan || '',
    desa: baris.desa || '',
    jamAntarDefault: baris.jam_antar_default || '16:00',
    dibuatPada: baris.dibuat_pada || '',
  };
}

function cariPesanan(id) {
  return db.prepare('SELECT * FROM pesanan WHERE id = ?').get(id);
}

function cariUserById(id) {
  return db.prepare('SELECT * FROM users WHERE id = ?').get(id);
}

function cariUserByEmail(email) {
  return db.prepare('SELECT * FROM users WHERE email = ?').get(email);
}

function cekDataPesanan(data) {
  const layanan = data.layanan || {};

  if (!data.namaPelanggan || !data.alamat) {
    return 'Nama pelanggan dan alamat wajib diisi';
  }
  if (!layanan.nama || !(Number(layanan.hargaPerKg) > 0)) {
    return 'Layanan wajib dipilih';
  }
  if (!(Number(data.beratKg) > 0)) {
    return 'Berat cucian harus lebih dari 0 kg';
  }
  if (!(Number(data.jarakKm) >= 0)) {
    return 'Jarak tidak valid';
  }
  if (!data.tanggalJemput || !data.jamJemput || !data.jamAntar) {
    return 'Jadwal penjemputan dan pengantaran wajib diisi';
  }
  return null;
}

app.get('/', (req, res) => {
  res.json({ pesan: 'Luvo API berjalan', waktu: new Date().toISOString() });
});

// ==========================================
// ENDPOINT AUTENTIKASI & KREDENSIAL PENGGUNA
// ==========================================

// 1. Register User Baru
app.post('/api/auth/register', (req, res) => {
  const data = req.body || {};
  const name = (data.name || '').trim();
  const email = (data.email || '').trim().toLowerCase();
  const password = data.password || '';
  const role = (data.role || 'user').trim();
  const noHp = (data.noHp || '').trim();
  const alamat = (data.alamat || '').trim();
  const lokasi = (data.lokasi || '').trim();
  const pinLokasiMaps = (data.pinLokasiMaps || '').trim();
  const provinsi = (data.provinsi || '').trim();
  const kota = (data.kota || '').trim();
  const kecamatan = (data.kecamatan || '').trim();
  const desa = (data.desa || '').trim();

  if (!name || !email || !password) {
    return res.status(400).json({ pesan: 'Nama, email, dan password wajib diisi!' });
  }

  if (!email.includes('@')) {
    return res.status(400).json({ pesan: 'Format email tidak valid (harus mengandung @)!' });
  }

  const userAda = cariUserByEmail(email);
  if (userAda) {
    catat(`   Registrasi gagal: email ${email} sudah terdaftar`);
    return res.status(409).json({ pesan: 'Email sudah terdaftar!' });
  }

  const sekarang = new Date().toISOString();
  const hasil = db.prepare(`
    INSERT INTO users (
      name, email, password, role, no_hp, alamat, lokasi,
      pin_lokasi_maps, provinsi, kota, kecamatan, desa, dibuat_pada
    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
  `).run(
    name,
    email,
    password,
    role,
    noHp,
    alamat,
    lokasi,
    pinLokasiMaps,
    provinsi,
    kota,
    kecamatan,
    desa,
    sekarang
  );

  const userBaru = cariUserById(hasil.lastInsertRowid);
  console.log('');
  catat('=== REGISTRASI PENGGUNA BARU ===');
  catat(`   ID       : #${userBaru.id}`);
  catat(`   Nama     : ${userBaru.name}`);
  catat(`   Email    : ${userBaru.email}`);
  catat(`   Role     : ${userBaru.role}`);
  catat(`   No HP    : ${userBaru.no_hp || '-'}`);
  catat(`   Wilayah  : ${userBaru.lokasi || '-'}`);
  catat(`   Alamat   : ${userBaru.alamat || '-'}`);
  catat(`   Pin Maps : ${userBaru.pin_lokasi_maps || '-'}`);
  console.log('');

  res.status(201).json({
    pesan: 'Registrasi berhasil',
    user: userKeJson(userBaru),
  });
});

// 2. Login User
app.post('/api/auth/login', (req, res) => {
  const data = req.body || {};
  const email = (data.email || '').trim().toLowerCase();
  const password = data.password || '';

  if (!email || !password) {
    return res.status(400).json({ pesan: 'Email dan password tidak boleh kosong!' });
  }

  const user = db.prepare('SELECT * FROM users WHERE email = ? AND password = ?').get(email, password);
  if (!user) {
    catat(`   Login gagal untuk email: ${email} (kredensial tidak cocok)`);
    return res.status(401).json({ pesan: 'Email atau password salah!' });
  }

  catat(`   Login berhasil: ${user.name} (${user.email}) [Role: ${user.role}]`);
  res.json({
    pesan: 'Login berhasil',
    user: userKeJson(user),
  });
});

// 3. Ambil Profil User berdasarkan ID
app.get('/api/auth/me/:id', (req, res) => {
  const user = cariUserById(req.params.id);
  if (!user) {
    return res.status(404).json({ pesan: 'Pengguna tidak ditemukan' });
  }
  res.json(userKeJson(user));
});

// 4. Update Jam Pengantaran Default Pengguna
app.patch('/api/auth/me/:id/jam-antar', (req, res) => {
  const id = req.params.id;
  const jamAntarDefault = (req.body || {}).jamAntarDefault || '16:00';
  const user = cariUserById(id);
  if (!user) {
    return res.status(404).json({ pesan: 'Pengguna tidak ditemukan' });
  }

  db.prepare('UPDATE users SET jam_antar_default = ? WHERE id = ?').run(jamAntarDefault, id);
  catat(`   Preferensi jam antar user #${id} (${user.name}) diubah ke: ${jamAntarDefault}`);

  res.json({
    pesan: 'Jam pengantaran default berhasil disimpan',
    user: userKeJson(cariUserById(id)),
  });
});

app.patch('/api/auth/jam-antar', (req, res) => {
  const data = req.body || {};
  const email = (data.email || '').trim().toLowerCase();
  const id = data.id;
  const jamAntarDefault = data.jamAntarDefault || '16:00';

  let user = null;
  if (id) {
    user = cariUserById(id);
  } else if (email) {
    user = cariUserByEmail(email);
  }

  if (!user) {
    return res.status(404).json({ pesan: 'Pengguna tidak ditemukan' });
  }

  db.prepare('UPDATE users SET jam_antar_default = ? WHERE id = ?').run(jamAntarDefault, user.id);
  catat(`   Preferensi jam antar user #${user.id} (${user.name}) diubah ke: ${jamAntarDefault}`);

  res.json({
    pesan: 'Jam pengantaran default berhasil disimpan',
    user: userKeJson(cariUserById(user.id)),
  });
});

// 5. Daftar Semua User (Admin / Debugging)
app.get('/api/auth/users', (req, res) => {
  const users = db.prepare('SELECT id, name, email, role, no_hp, alamat, lokasi, pin_lokasi_maps, provinsi, kota, kecamatan, desa, dibuat_pada FROM users ORDER BY id ASC').all();
  res.json(users.map(userKeJson));
});

// ==========================================
// ENDPOINT PESANAN LAUNDRY
// ==========================================

const daftarLaundry = db.prepare('SELECT * FROM laundry ORDER BY id');
const cariLaundry = db.prepare('SELECT * FROM laundry WHERE id = ?');
const daftarLayanan = db.prepare(
  'SELECT nama, harga_per_kg, estimasi FROM layanan_laundry WHERE laundry_id = ? ORDER BY id'
);

function laundryKeJson(laundry) {
  return {
    ...laundry,
    layanan: daftarLayanan.all(laundry.id).map(({ nama, harga_per_kg, estimasi }) => ({
      nama,
      harga: rupiah(harga_per_kg) + '/kg',
      estimasi,
    })),
  };
}

app.get('/api/laundry', (req, res) => {
  res.json(daftarLaundry.all().map(laundryKeJson));
});

app.get('/api/laundry/:id', (req, res) => {
  const id = Number(req.params.id);
  const laundry = Number.isSafeInteger(id) && id > 0 ? cariLaundry.get(id) : null;
  if (!laundry) return res.status(404).json({ pesan: 'Laundry tidak ditemukan' });
  res.json(laundryKeJson(laundry));
});

app.get('/api/pesanan', (req, res) => {
  const daftar = db.prepare('SELECT * FROM pesanan ORDER BY id DESC').all();
  const menunggu = daftar.filter((b) => b.status === 'menungguKonfirmasi');
  catat(
    `   Mitra memuat daftar pesanan: ${daftar.length} total, ${menunggu.length} menunggu konfirmasi`
  );
  res.json(daftar.map(keJson));
});

app.get('/api/pesanan/:id', (req, res) => {
  const baris = cariPesanan(req.params.id);
  if (!baris) {
    return res.status(404).json({ pesan: 'Pesanan tidak ditemukan' });
  }
  res.json(keJson(baris));
});

app.post('/api/pesanan', (req, res) => {
  const data = req.body || {};
  const kesalahan = cekDataPesanan(data);
  if (kesalahan) {
    catat(`   Pesanan ditolak server, data tidak valid: ${kesalahan}`);
    return res.status(400).json({ pesan: kesalahan });
  }

  const hargaPerKg = Number(data.layanan.hargaPerKg);
  const beratKg = Number(data.beratKg);
  const jarakKm = Number(data.jarakKm);
  const biayaLayanan = Math.round(hargaPerKg * beratKg);
  const biayaAntarJemput = Math.round(TARIF_ANTAR_JEMPUT_PER_KM * jarakKm);

  const hasil = db
    .prepare(
      `INSERT INTO pesanan (
        nama_pelanggan, alamat, jarak_km, layanan, deskripsi_layanan,
        estimasi_layanan, harga_per_kg, berat_kg, catatan, tanggal_jemput,
        jam_jemput, jam_antar, biaya_layanan, biaya_antar_jemput,
        total_harga, dibuat_pada
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`
    )
    .run(
      data.namaPelanggan,
      data.alamat,
      jarakKm,
      data.layanan.nama,
      data.layanan.deskripsi || '',
      data.layanan.estimasi || '',
      hargaPerKg,
      beratKg,
      data.catatan || '',
      data.tanggalJemput,
      data.jamJemput,
      data.jamAntar,
      biayaLayanan,
      biayaAntarJemput,
      biayaLayanan + biayaAntarJemput,
      new Date().toISOString()
    );

  const tersimpan = cariPesanan(hasil.lastInsertRowid);
  console.log('');
  catat('=== PESANAN BARU MASUK ===');
  catat(`   Nomor    : #${tersimpan.id}`);
  catat(`   Pelanggan: ${tersimpan.nama_pelanggan}`);
  catat(`   Alamat   : ${tersimpan.alamat} (${tersimpan.jarak_km} km)`);
  catat(`   Layanan  : ${tersimpan.layanan} ${tersimpan.berat_kg} kg`);
  catat(`   Catatan  : ${tersimpan.catatan || '-'}`);
  catat(`   Jemput   : ${tersimpan.tanggal_jemput} ${tersimpan.jam_jemput}`);
  catat(`   Antar    : pukul ${tersimpan.jam_antar}`);
  catat(
    `   Biaya    : layanan ${rupiah(tersimpan.biaya_layanan)} + antar-jemput ${rupiah(tersimpan.biaya_antar_jemput)}`
  );
  catat(`   TOTAL    : ${rupiah(tersimpan.total_harga)}`);
  catat('   Status   : Menunggu Konfirmasi mitra');
  console.log('');

  res.status(201).json(keJson(tersimpan));
});

app.patch('/api/pesanan/:id/status', (req, res) => {
  const baris = cariPesanan(req.params.id);
  if (!baris) {
    return res.status(404).json({ pesan: 'Pesanan tidak ditemukan' });
  }

  const status = (req.body || {}).status;
  const alasanTolak = (req.body || {}).alasanTolak || '';
  if (!DAFTAR_STATUS.includes(status)) {
    return res.status(400).json({ pesan: 'Status tidak valid' });
  }
  if (baris.status !== 'menungguKonfirmasi') {
    return res.status(409).json({ pesan: 'Pesanan sudah diproses sebelumnya' });
  }

  db.prepare('UPDATE pesanan SET status = ?, alasan_tolak = ? WHERE id = ?').run(
    status,
    status === 'ditolak' ? alasanTolak : '',
    baris.id
  );

  console.log('');
  catat('=== MITRA MEMPROSES PESANAN ===');
  catat(`   Nomor    : #${baris.id} (${baris.nama_pelanggan})`);
  catat(`   Status   : ${status === 'diterima' ? 'DITERIMA' : 'DITOLAK'}`);
  if (status === 'ditolak') {
    catat(`   Alasan   : ${alasanTolak || '-'}`);
  }
  console.log('');

  res.json(keJson(cariPesanan(baris.id)));
});

app.use((req, res) => {
  res.status(404).json({ pesan: 'Endpoint tidak ditemukan' });
});

app.use((err, req, res, next) => {
  if (err.type === 'entity.parse.failed') {
    return res.status(400).json({ pesan: 'Format JSON tidak valid' });
  }
  console.error(err);
  res.status(500).json({ pesan: 'Terjadi kesalahan pada server' });
});

app.listen(PORT, () => {
  const jumlahPesanan = db.prepare('SELECT COUNT(*) AS n FROM pesanan').get().n;
  const jumlahUsers = db.prepare('SELECT COUNT(*) AS n FROM users').get().n;
  console.log('');
  console.log('========================================');
  console.log('  Luvo API siap berjalan');
  console.log(`  Alamat   : http://localhost:${PORT}`);
  console.log(`  Database : ${db.NAMA_FILE}`);
  console.log(`  Data     : ${jumlahUsers} pengguna, ${jumlahPesanan} pesanan`);
  console.log('========================================');
  console.log('');
});
