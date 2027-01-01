const path = require('path');
const { DatabaseSync } = require('node:sqlite');

const NAMA_FILE = process.env.DB_FILE || 'luvo.db';
const db = new DatabaseSync(NAMA_FILE === ':memory:' ? NAMA_FILE : path.join(__dirname, NAMA_FILE));

db.exec('PRAGMA foreign_keys = ON');

db.exec(`
  CREATE TABLE IF NOT EXISTS pesanan (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    nama_pelanggan TEXT NOT NULL,
    alamat TEXT NOT NULL,
    jarak_km REAL NOT NULL,
    layanan TEXT NOT NULL,
    deskripsi_layanan TEXT NOT NULL DEFAULT '',
    estimasi_layanan TEXT NOT NULL DEFAULT '',
    harga_per_kg INTEGER NOT NULL,
    berat_kg REAL NOT NULL,
    catatan TEXT NOT NULL DEFAULT '',
    tanggal_jemput TEXT NOT NULL,
    jam_jemput TEXT NOT NULL,
    jam_antar TEXT NOT NULL,
    biaya_layanan INTEGER NOT NULL,
    biaya_antar_jemput INTEGER NOT NULL,
    total_harga INTEGER NOT NULL,
    status TEXT NOT NULL DEFAULT 'menungguKonfirmasi',
    alasan_tolak TEXT NOT NULL DEFAULT '',
    dibuat_pada TEXT NOT NULL,
    user_id INTEGER,
    estimasi_selesai TEXT NOT NULL DEFAULT '',
    tambahan_estimasi_hari INTEGER NOT NULL DEFAULT 0
  )
`);

db.exec(`
  CREATE TABLE IF NOT EXISTS users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE,
    password TEXT NOT NULL,
    role TEXT NOT NULL DEFAULT 'user',
    no_hp TEXT DEFAULT '',
    alamat TEXT DEFAULT '',
    lokasi TEXT DEFAULT '',
    pin_lokasi_maps TEXT DEFAULT '',
    provinsi TEXT DEFAULT '',
    kota TEXT DEFAULT '',
    kecamatan TEXT DEFAULT '',
    desa TEXT DEFAULT '',
    jam_antar_default TEXT DEFAULT '16:00',
    dibuat_pada TEXT NOT NULL
  )
`);

function tambahKolomJikaBelumAda(namaTabel, namaKolom, definisi) {
  const kolom = db.prepare(`PRAGMA table_info(${namaTabel})`).all();

  if (!kolom.some((item) => item.name === namaKolom)) {
    db.exec(`ALTER TABLE ${namaTabel} ADD COLUMN ${namaKolom} ${definisi}`);
  }
}

tambahKolomJikaBelumAda('pesanan', 'user_id', 'INTEGER');
tambahKolomJikaBelumAda(
  'pesanan',
  'estimasi_selesai',
  "TEXT NOT NULL DEFAULT ''"
);
tambahKolomJikaBelumAda(
  'pesanan',
  'tambahan_estimasi_hari',
  'INTEGER NOT NULL DEFAULT 0'
);
tambahKolomJikaBelumAda('users', 'jam_antar_default', "TEXT DEFAULT '16:00'");
tambahKolomJikaBelumAda('pesanan', 'berat_akhir_kg', 'REAL');

// Hapus hanya akun contoh bawaan versi lama; akun riil tetap dipertahankan.
db.prepare("DELETE FROM users WHERE email IN ('user@test.com', 'merchant@test.com')").run();

db.exec(`
  CREATE TABLE IF NOT EXISTS riwayat_status_pesanan (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    pesanan_id INTEGER NOT NULL,
    status TEXT NOT NULL,
    keterangan TEXT NOT NULL DEFAULT '',
    dibuat_pada TEXT NOT NULL,
    FOREIGN KEY (pesanan_id) REFERENCES pesanan(id) ON DELETE CASCADE
  );

  CREATE INDEX IF NOT EXISTS idx_riwayat_status_pesanan_id
  ON riwayat_status_pesanan(pesanan_id, id);

  CREATE TABLE IF NOT EXISTS pengaturan_kapasitas (
    id INTEGER PRIMARY KEY CHECK (id = 1),
    kapasitas_harian_kg REAL,
    diperbarui_pada TEXT NOT NULL
  );

  INSERT OR IGNORE INTO pengaturan_kapasitas (
    id, kapasitas_harian_kg, diperbarui_pada
  ) VALUES (1, NULL, '${new Date().toISOString()}');

  INSERT INTO riwayat_status_pesanan (
    pesanan_id, status, keterangan, dibuat_pada
  )
  SELECT
    p.id,
    p.status,
    'Status awal pesanan',
    p.dibuat_pada
  FROM pesanan p
  WHERE NOT EXISTS (
    SELECT 1
    FROM riwayat_status_pesanan r
    WHERE r.pesanan_id = p.id
  );
`);

db.exec(`
  CREATE TABLE IF NOT EXISTS sesi (
    token_hash TEXT PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    kedaluwarsa TEXT NOT NULL
  );
`);

db.exec(`
  CREATE TABLE IF NOT EXISTS notifikasi (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    judul TEXT NOT NULL,
    pesan TEXT NOT NULL,
    tipe TEXT NOT NULL,
    pesanan_id INTEGER REFERENCES pesanan(id) ON DELETE CASCADE,
    dibaca INTEGER NOT NULL DEFAULT 0,
    dibuat_pada TEXT NOT NULL
  );
  CREATE INDEX IF NOT EXISTS idx_notifikasi_penerima
  ON notifikasi(user_id, id DESC);
`);

db.exec(`
  BEGIN;

  CREATE TABLE IF NOT EXISTS laundry (
    id INTEGER PRIMARY KEY,
    nama TEXT NOT NULL,
    lokasi TEXT NOT NULL,
    jam_operasional TEXT NOT NULL,
    latitude REAL,
    longitude REAL
  );

  CREATE TABLE IF NOT EXISTS layanan_laundry (
    id INTEGER PRIMARY KEY,
    laundry_id INTEGER NOT NULL REFERENCES laundry(id),
    nama TEXT NOT NULL,
    harga_per_kg INTEGER NOT NULL CHECK (harga_per_kg > 0),
    estimasi TEXT NOT NULL
  );

  DELETE FROM layanan_laundry
  WHERE laundry_id = 1 AND EXISTS (
    SELECT 1 FROM laundry WHERE id = 1 AND nama = 'Laundry Lauza'
      AND lokasi = 'Jl. Batununggal Indah Raya No.172, Batununggal, Kec. Bandung Kidul, Kota Bandung, Jawa Barat 40266'
  ) AND (
    (id = 1 AND nama = 'Cuci Kiloan' AND harga_per_kg = 7000 AND estimasi = '2 hari') OR
    (id = 2 AND nama = 'Cuci Setrika' AND harga_per_kg = 10000 AND estimasi = '2 hari')
  );

  DELETE FROM laundry
  WHERE id = 1 AND nama = 'Laundry Lauza'
    AND lokasi = 'Jl. Batununggal Indah Raya No.172, Batununggal, Kec. Bandung Kidul, Kota Bandung, Jawa Barat 40266'
    AND NOT EXISTS (SELECT 1 FROM layanan_laundry WHERE laundry_id = 1);

  COMMIT;
`);

// Akun lama tetap dapat dipakai, tetapi password plaintext tidak boleh tersisa.
const { passwordHash } = require('./auth_password');
for (const user of db.prepare('SELECT id, password FROM users').all()) {
  if (!user.password.startsWith('scrypt:')) {
    db.prepare('UPDATE users SET password = ? WHERE id = ?')
      .run(passwordHash(user.password), user.id);
  }
}

module.exports = db;
module.exports.NAMA_FILE = NAMA_FILE;
