const express = require('express');
const db = require('./database');

const PORT = process.env.PORT || 3000;
const TARIF_ANTAR_JEMPUT_PER_KM = 2000;

const DAFTAR_STATUS = [
  'menungguKonfirmasi',
  'diterima',
  'dijemput',
  'sedangDikerjakan',
  'siapDiantar',
  'selesai',
  'ditolak',
  'dibatalkan',
];

const TRANSISI_STATUS = {
  menungguKonfirmasi: ['diterima', 'ditolak', 'dibatalkan'],
  diterima: ['dijemput', 'dibatalkan'],
  dijemput: ['sedangDikerjakan'],
  sedangDikerjakan: ['siapDiantar'],
  siapDiantar: ['selesai'],
  selesai: [],
  ditolak: [],
  dibatalkan: [],
};

const app = express();

app.use(express.json());

app.use((req, res, next) => {
  const mulai = Date.now();

  res.on('finish', () => {
    console.log(
      `[${new Date().toLocaleTimeString('id-ID')}] ${req.method} ${req.originalUrl} -> ${res.statusCode} (${Date.now() - mulai}ms)`
    );
  });

  next();
});

app.use((req, res, next) => {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, POST, PATCH, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization');

  if (req.method === 'OPTIONS') {
    return res.sendStatus(204);
  }

  next();
});

function rupiah(angka) {
  return 'Rp' + Number(angka).toLocaleString('id-ID');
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

function statusKeJson(baris) {
  return {
    id: baris.id,
    pesananId: baris.pesanan_id,
    status: baris.status,
    keterangan: baris.keterangan,
    dibuatPada: baris.dibuat_pada,
  };
}

function keJson(baris) {
  return {
    id: baris.id,
    userId: baris.user_id,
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
    estimasiSelesai: baris.estimasi_selesai || '',
    tambahanEstimasiHari: baris.tambahan_estimasi_hari || 0,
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

function catatRiwayat(pesananId, status, keterangan = '') {
  db.prepare(`
    INSERT INTO riwayat_status_pesanan (
      pesanan_id, status, keterangan, dibuat_pada
    ) VALUES (?, ?, ?, ?)
  `).run(
    pesananId,
    status,
    keterangan,
    new Date().toISOString()
  );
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

function ambilRingkasanKapasitas(tanggal) {
  const pengaturan = db.prepare(`
    SELECT kapasitas_harian_kg
    FROM pengaturan_kapasitas
    WHERE id = 1
  `).get();

  const terpakai = db.prepare(`
    SELECT COALESCE(SUM(berat_kg), 0) AS total
    FROM pesanan
    WHERE tanggal_jemput = ?
    AND status NOT IN ('ditolak', 'dibatalkan')
  `).get(tanggal);

  const kapasitas = pengaturan?.kapasitas_harian_kg ?? null;
  const total = Number(terpakai.total);

  return {
    tanggal,
    kapasitasHarianKg: kapasitas,
    terpakaiKg: total,
    sisaKg: kapasitas == null ? null : Math.max(0, kapasitas - total),
    overload: kapasitas != null && total > kapasitas,
  };
}

function laundryKeJson(laundry) {
  const layanan = db.prepare(`
    SELECT nama, harga_per_kg, estimasi
    FROM layanan_laundry
    WHERE laundry_id = ?
    ORDER BY id
  `).all(laundry.id);

  return {
    ...laundry,
    layanan: layanan.map((item) => ({
      nama: item.nama,
      harga: rupiah(item.harga_per_kg) + '/kg',
      estimasi: item.estimasi,
    })),
  };
}

app.get('/', (req, res) => {
  res.json({
    pesan: 'Luvo API berjalan',
    waktu: new Date().toISOString(),
  });
});

app.post('/api/auth/register', (req, res) => {
  const data = req.body || {};
  const name = (data.name || '').trim();
  const email = (data.email || '').trim().toLowerCase();
  const password = data.password || '';
  const role = (data.role || 'user').trim();

  if (!name || !email || !password) {
    return res.status(400).json({
      pesan: 'Nama, email, dan password wajib diisi!',
    });
  }

  if (!email.includes('@')) {
    return res.status(400).json({
      pesan: 'Format email tidak valid',
    });
  }

  if (!['user', 'merchant'].includes(role)) {
    return res.status(400).json({
      pesan: 'Role pengguna tidak valid',
    });
  }

  if (cariUserByEmail(email)) {
    return res.status(409).json({
      pesan: 'Email sudah terdaftar!',
    });
  }

  const hasil = db.prepare(`
    INSERT INTO users (
      name, email, password, role, no_hp, alamat, lokasi,
      pin_lokasi_maps, provinsi, kota, kecamatan, desa,
      dibuat_pada
    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
  `).run(
    name,
    email,
    password,
    role,
    data.noHp || '',
    data.alamat || '',
    data.lokasi || '',
    data.pinLokasiMaps || '',
    data.provinsi || '',
    data.kota || '',
    data.kecamatan || '',
    data.desa || '',
    new Date().toISOString()
  );

  res.status(201).json({
    pesan: 'Registrasi berhasil',
    user: userKeJson(cariUserById(hasil.lastInsertRowid)),
  });
});

app.post('/api/auth/login', (req, res) => {
  const email = (req.body?.email || '').trim().toLowerCase();
  const password = req.body?.password || '';

  if (!email || !password) {
    return res.status(400).json({
      pesan: 'Email dan password tidak boleh kosong!',
    });
  }

  const user = db.prepare(`
    SELECT * FROM users
    WHERE email = ? AND password = ?
  `).get(email, password);

  if (!user) {
    return res.status(401).json({
      pesan: 'Email atau password salah!',
    });
  }

  res.json({
    pesan: 'Login berhasil',
    user: userKeJson(user),
  });
});

app.get('/api/auth/me/:id', (req, res) => {
  const user = cariUserById(req.params.id);

  if (!user) {
    return res.status(404).json({
      pesan: 'Pengguna tidak ditemukan',
    });
  }

  res.json(userKeJson(user));
});

app.patch('/api/auth/me/:id/jam-antar', (req, res) => {
  const user = cariUserById(req.params.id);
  const jam = req.body?.jamAntarDefault || '16:00';

  if (!user) {
    return res.status(404).json({
      pesan: 'Pengguna tidak ditemukan',
    });
  }

  db.prepare(`
    UPDATE users SET jam_antar_default = ?
    WHERE id = ?
  `).run(jam, user.id);

  res.json({
    pesan: 'Jam pengantaran default berhasil disimpan',
    user: userKeJson(cariUserById(user.id)),
  });
});

app.patch('/api/auth/jam-antar', (req, res) => {
  const data = req.body || {};
  let user = null;

  if (data.id) {
    user = cariUserById(data.id);
  } else if (data.email) {
    user = cariUserByEmail(data.email.trim().toLowerCase());
  }

  if (!user) {
    return res.status(404).json({
      pesan: 'Pengguna tidak ditemukan',
    });
  }

  db.prepare(`
    UPDATE users SET jam_antar_default = ?
    WHERE id = ?
  `).run(data.jamAntarDefault || '16:00', user.id);

  res.json({
    pesan: 'Jam pengantaran default berhasil disimpan',
    user: userKeJson(cariUserById(user.id)),
  });
});

app.get('/api/auth/users', (req, res) => {
  const users = db.prepare(`
    SELECT * FROM users ORDER BY id ASC
  `).all();

  res.json(users.map(userKeJson));
});

app.get('/api/laundry', (req, res) => {
  const daftar = db.prepare(`
    SELECT * FROM laundry ORDER BY id
  `).all();

  res.json(daftar.map(laundryKeJson));
});

app.get('/api/laundry/:id', (req, res) => {
  const laundry = db.prepare(`
    SELECT * FROM laundry WHERE id = ?
  `).get(req.params.id);

  if (!laundry) {
    return res.status(404).json({
      pesan: 'Laundry tidak ditemukan',
    });
  }

  res.json(laundryKeJson(laundry));
});

app.get('/api/pesanan/riwayat', (req, res) => {
  const userId = req.query.userId;

  let daftar;

  if (userId !== undefined) {
    const id = Number(userId);

    if (!Number.isSafeInteger(id) || id <= 0) {
      return res.status(400).json({
        pesan: 'User ID tidak valid',
      });
    }

    daftar = db.prepare(`
      SELECT * FROM pesanan
      WHERE user_id = ?
      ORDER BY id DESC
    `).all(id);
  } else {
    daftar = db.prepare(`
      SELECT * FROM pesanan
      ORDER BY id DESC
    `).all();
  }

  res.json(daftar.map(keJson));
});

app.get('/api/pesanan', (req, res) => {
  const userId = req.query.userId;

  let daftar;

  if (userId !== undefined) {
    const id = Number(userId);

    if (!Number.isSafeInteger(id) || id <= 0) {
      return res.status(400).json({
        pesan: 'User ID tidak valid',
      });
    }

    daftar = db.prepare(`
      SELECT * FROM pesanan
      WHERE user_id = ?
      ORDER BY id DESC
    `).all(id);
  } else {
    daftar = db.prepare(`
      SELECT * FROM pesanan
      ORDER BY id DESC
    `).all();
  }

  res.json(daftar.map(keJson));
});

app.get('/api/pesanan/:id/riwayat', (req, res) => {
  const pesanan = cariPesanan(req.params.id);

  if (!pesanan) {
    return res.status(404).json({
      pesan: 'Pesanan tidak ditemukan',
    });
  }

  const riwayat = db.prepare(`
    SELECT * FROM riwayat_status_pesanan
    WHERE pesanan_id = ?
    ORDER BY id ASC
  `).all(pesanan.id);

  res.json(riwayat.map(statusKeJson));
});

app.get('/api/pesanan/:id', (req, res) => {
  const pesanan = cariPesanan(req.params.id);

  if (!pesanan) {
    return res.status(404).json({
      pesan: 'Pesanan tidak ditemukan',
    });
  }

  res.json(keJson(pesanan));
});

app.post('/api/pesanan', (req, res) => {
  const data = req.body || {};
  const kesalahan = cekDataPesanan(data);

  if (kesalahan) {
    return res.status(400).json({
      pesan: kesalahan,
    });
  }

  const userId = data.userId == null ? null : Number(data.userId);

  if (userId != null && (!Number.isSafeInteger(userId) || !cariUserById(userId))) {
    return res.status(400).json({
      pesan: 'Pengguna tidak ditemukan',
    });
  }

  const hargaPerKg = Number(data.layanan.hargaPerKg);
  const beratKg = Number(data.beratKg);
  const jarakKm = Number(data.jarakKm);
  const biayaLayanan = Math.round(hargaPerKg * beratKg);
  const biayaAntarJemput = Math.round(
    TARIF_ANTAR_JEMPUT_PER_KM * jarakKm
  );
  const dibuatPada = new Date().toISOString();

  const hasil = db.prepare(`
    INSERT INTO pesanan (
      nama_pelanggan, alamat, jarak_km, layanan,
      deskripsi_layanan, estimasi_layanan, harga_per_kg,
      berat_kg, catatan, tanggal_jemput, jam_jemput,
      jam_antar, biaya_layanan, biaya_antar_jemput,
      total_harga, status, alasan_tolak, dibuat_pada, user_id
    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
  `).run(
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
    'menungguKonfirmasi',
    '',
    dibuatPada,
    userId
  );

  const pesananId = Number(hasil.lastInsertRowid);

  catatRiwayat(
    pesananId,
    'menungguKonfirmasi',
    'Pesanan berhasil dibuat'
  );

  res.status(201).json(keJson(cariPesanan(pesananId)));
});

app.patch('/api/pesanan/:id/status', (req, res) => {
  const pesanan = cariPesanan(req.params.id);

  if (!pesanan) {
    return res.status(404).json({
      pesan: 'Pesanan tidak ditemukan',
    });
  }

  const status = req.body?.status;
  const alasanTolak = req.body?.alasanTolak || '';
  const keterangan = req.body?.keterangan || '';

  if (!DAFTAR_STATUS.includes(status)) {
    return res.status(400).json({
      pesan: 'Status tidak valid',
    });
  }

  const statusSelanjutnya = TRANSISI_STATUS[pesanan.status] || [];

  if (!statusSelanjutnya.includes(status)) {
    return res.status(409).json({
      pesan: `Status tidak dapat diubah dari ${pesanan.status} menjadi ${status}`,
    });
  }

  db.prepare(`
    UPDATE pesanan
    SET status = ?, alasan_tolak = ?
    WHERE id = ?
  `).run(
    status,
    status === 'ditolak' ? alasanTolak : '',
    pesanan.id
  );

  const catatan = status === 'ditolak'
    ? `Pesanan ditolak. ${alasanTolak}`
    : keterangan || `Status pesanan diperbarui menjadi ${status}`;

  catatRiwayat(pesanan.id, status, catatan);

  res.json(keJson(cariPesanan(pesanan.id)));
});

app.get('/api/kapasitas', (req, res) => {
  const tanggal = req.query.tanggal || new Date().toISOString().slice(0, 10);

  if (!/^\d{4}-\d{2}-\d{2}$/.test(tanggal)) {
    return res.status(400).json({
      pesan: 'Format tanggal harus YYYY-MM-DD',
    });
  }

  res.json(ambilRingkasanKapasitas(tanggal));
});

app.patch('/api/kapasitas', (req, res) => {
  const kapasitas = Number(req.body?.kapasitasHarianKg);

  if (!Number.isFinite(kapasitas) || kapasitas <= 0) {
    return res.status(400).json({
      pesan: 'Kapasitas harian harus lebih dari 0 kg',
    });
  }

  db.prepare(`
    UPDATE pengaturan_kapasitas
    SET kapasitas_harian_kg = ?, diperbarui_pada = ?
    WHERE id = 1
  `).run(kapasitas, new Date().toISOString());

  res.json({
    pesan: 'Kapasitas harian berhasil diperbarui',
    kapasitasHarianKg: kapasitas,
  });
});

app.use((req, res) => {
  res.status(404).json({
    pesan: 'Endpoint tidak ditemukan',
  });
});

app.use((err, req, res, next) => {
  if (err.type === 'entity.parse.failed') {
    return res.status(400).json({
      pesan: 'Format JSON tidak valid',
    });
  }

  console.error(err);

  res.status(500).json({
    pesan: 'Terjadi kesalahan pada server',
  });
});

app.listen(PORT, () => {
  const jumlahPesanan = db.prepare(`
    SELECT COUNT(*) AS total FROM pesanan
  `).get().total;

  const jumlahUsers = db.prepare(`
    SELECT COUNT(*) AS total FROM users
  `).get().total;

  console.log('');
  console.log('========================================');
  console.log('  Luvo API siap berjalan');
  console.log(`  Alamat   : http://localhost:${PORT}`);
  console.log(`  Database : ${db.NAMA_FILE}`);
  console.log(`  Data     : ${jumlahUsers} pengguna, ${jumlahPesanan} pesanan`);
  console.log('========================================');
  console.log('');
});
