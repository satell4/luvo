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

const hitungUser = db.prepare('SELECT COUNT(*) AS total FROM users').get().total;

if (hitungUser === 0) {
  const insertUser = db.prepare(`
    INSERT INTO users (
      name, email, password, role, no_hp, alamat, lokasi,
      pin_lokasi_maps, provinsi, kota, kecamatan, desa,
      jam_antar_default, dibuat_pada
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

  INSERT OR IGNORE INTO laundry (
    id, nama, lokasi, jam_operasional
  ) VALUES (
    1,
    'Laundry Lauza',
    'Jl. Batununggal Indah Raya No.172, Batununggal, Kec. Bandung Kidul, Kota Bandung, Jawa Barat 40266',
    '08.00 - 20.00'
  );

  INSERT OR IGNORE INTO layanan_laundry (
    id, laundry_id, nama, harga_per_kg, estimasi
  ) VALUES
    (1, 1, 'Cuci Kiloan', 7000, '2 hari'),
    (2, 1, 'Cuci Setrika', 10000, '2 hari');

  UPDATE laundry
  SET latitude = -6.9578, longitude = 107.6334
  WHERE id = 1 AND latitude IS NULL;

  COMMIT;
`);

module.exports = db;
module.exports.NAMA_FILE = NAMA_FILE;
