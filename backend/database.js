const path = require('path');
const { DatabaseSync } = require('node:sqlite');

const NAMA_FILE = process.env.DB_FILE || 'luvo.db';

const db = new DatabaseSync(path.join(__dirname, NAMA_FILE));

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

module.exports = db;
module.exports.NAMA_FILE = NAMA_FILE;
