const path = require('path');
const { DatabaseSync } = require('node:sqlite');

const NAMA_FILE = process.env.DB_FILE || 'luvo.db';

const db = new DatabaseSync(path.join(__dirname, NAMA_FILE));

// 1. Tabel Pesanan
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
    dibuat_pada TEXT NOT NULL
  )
`);

// 2. Tabel Users (Kredensial, Wilayah, dan Preferensi Jam Antar)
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

// Migrasi kolom jika tabel lama belum memiliki jam_antar_default
try {
  db.exec("ALTER TABLE users ADD COLUMN jam_antar_default TEXT DEFAULT '16:00'");
} catch (_) {}

// Seed default users jika tabel users masih kosong
const hitungUser = db.prepare('SELECT COUNT(*) AS total FROM users').get().total;
if (hitungUser === 0) {
  const insertUser = db.prepare(`
    INSERT INTO users (
      name, email, password, role, no_hp, alamat, lokasi,
      pin_lokasi_maps, provinsi, kota, kecamatan, desa, jam_antar_default, dibuat_pada
    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
  `);

  insertUser.run(
    'Demo User',
    'user@test.com',
    '123',
    'user',
    '628123456789',
    'Jl. Sukabirus No. 12',
    'Dayeuhkolot, Kabupaten Bandung, Jawa Barat',
    '-6.9730, 107.6300',
    'Jawa Barat',
    'Kabupaten Bandung',
    'Dayeuhkolot',
    'Dayeuhkolot',
    '16:00',
    new Date().toISOString()
  );

  insertUser.run(
    'Demo Merchant',
    'merchant@test.com',
    '123',
    'merchant',
    '628987654321',
    'Jl. Telekomunikasi No. 1',
    'Dayeuhkolot, Kabupaten Bandung, Jawa Barat',
    '-6.9740, 107.6315',
    'Jawa Barat',
    'Kabupaten Bandung',
    'Dayeuhkolot',
    'Sukapura',
    '16:00',
    new Date().toISOString()
  );
}

module.exports = db;
module.exports.NAMA_FILE = NAMA_FILE;
