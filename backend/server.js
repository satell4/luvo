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
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type');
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

function cariPesanan(id) {
  return db.prepare('SELECT * FROM pesanan WHERE id = ?').get(id);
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
  res.json({ pesan: 'Luvo API berjalan' });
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
  const jumlah = db.prepare('SELECT COUNT(*) AS n FROM pesanan').get().n;
  console.log('');
  console.log('========================================');
  console.log('  Luvo API siap menerima pesanan');
  console.log(`  Alamat : http://localhost:${PORT}`);
  console.log(`  Database: ${db.NAMA_FILE} (${jumlah} pesanan tersimpan)`);
  console.log('========================================');
  console.log('');
});
