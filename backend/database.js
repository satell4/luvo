const path = require('path');
require('dotenv').config({ path: path.join(__dirname, '.env') });

const { Pool } = require('pg');

const isMemoryTest = process.env.DB_FILE === ':memory:' || !process.env.DATABASE_URL;


if (isMemoryTest) {
  const { DatabaseSync } = require('node:sqlite');
  const db = new DatabaseSync(':memory:');
  db.exec('PRAGMA foreign_keys = ON');

  db.exec(`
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
    INSERT OR IGNORE INTO laundry (id, nama, lokasi, jam_operasional, latitude, longitude)
    VALUES (1, 'Laundry Lauza', 'Jl. Batununggal Indah Raya No.172, Batununggal, Kec. Bandung Kidul, Kota Bandung, Jawa Barat 40266', '08.00 - 20.00', -6.9578, 107.6334);
    INSERT OR IGNORE INTO layanan_laundry (id, laundry_id, nama, harga_per_kg, estimasi)
    VALUES (1, 1, 'Cuci Kiloan', 7000, '2 hari'), (2, 1, 'Cuci Setrika', 10000, '2 hari');
  `);

  module.exports = {
    isPostgres: false,
    NAMA_FILE: ':memory:',
    sqliteDb: db,
    prepare: (...args) => db.prepare(...args),
    exec: (...args) => db.exec(...args),
    close: () => db.close(),
    initDatabase: async () => {},
  };
  return;
}


const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
  ssl: process.env.DATABASE_URL.includes('localhost') || process.env.DATABASE_URL.includes('127.0.0.1')
    ? false
    : { rejectUnauthorized: false },
});

// Error handling untuk koneksi pool yang idle agar tidak membuat server crash
pool.on('error', (err) => {
  console.error('[PostgreSQL Pool Error]:', err.message);
});

async function initDatabase() {
  const client = await pool.connect();

  try {
    await client.query('BEGIN');

    
    await client.query(`
      CREATE TABLE IF NOT EXISTS users (
        id SERIAL PRIMARY KEY,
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

   
    await client.query(`
      CREATE TABLE IF NOT EXISTS laundry (
        id SERIAL PRIMARY KEY,
        nama TEXT NOT NULL,
        lokasi TEXT NOT NULL,
        jam_operasional TEXT NOT NULL,
        latitude DOUBLE PRECISION,
        longitude DOUBLE PRECISION
      )
    `);

    
    await client.query(`
      CREATE TABLE IF NOT EXISTS layanan_laundry (
        id SERIAL PRIMARY KEY,
        laundry_id INTEGER NOT NULL REFERENCES laundry(id) ON DELETE CASCADE,
        nama TEXT NOT NULL,
        harga_per_kg INTEGER NOT NULL CHECK (harga_per_kg > 0),
        estimasi TEXT NOT NULL
      )
    `);

    
    await client.query(`
      CREATE TABLE IF NOT EXISTS pesanan (
        id SERIAL PRIMARY KEY,
        nama_pelanggan TEXT NOT NULL,
        alamat TEXT NOT NULL,
        jarak_km DOUBLE PRECISION NOT NULL,
        layanan TEXT NOT NULL,
        deskripsi_layanan TEXT NOT NULL DEFAULT '',
        estimasi_layanan TEXT NOT NULL DEFAULT '',
        harga_per_kg INTEGER NOT NULL,
        berat_kg DOUBLE PRECISION NOT NULL,
        berat_akhir_kg DOUBLE PRECISION,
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
        user_id INTEGER REFERENCES users(id) ON DELETE SET NULL,
        estimasi_selesai TEXT NOT NULL DEFAULT '',
        tambahan_estimasi_hari INTEGER NOT NULL DEFAULT 0,
        foto_dokumentasi_url TEXT NOT NULL DEFAULT ''
      )
    `);

    
    await client.query(`
      ALTER TABLE pesanan
      ADD COLUMN IF NOT EXISTS foto_dokumentasi_url TEXT NOT NULL DEFAULT ''
    `);

    
    await client.query(`
      CREATE TABLE IF NOT EXISTS riwayat_status_pesanan (
        id SERIAL PRIMARY KEY,
        pesanan_id INTEGER NOT NULL REFERENCES pesanan(id) ON DELETE CASCADE,
        status TEXT NOT NULL,
        keterangan TEXT NOT NULL DEFAULT '',
        dibuat_pada TEXT NOT NULL
      )
    `);

    await client.query(`
      CREATE INDEX IF NOT EXISTS idx_riwayat_status_pesanan_id
      ON riwayat_status_pesanan(pesanan_id, id)
    `);

    
    await client.query(`
      CREATE TABLE IF NOT EXISTS pengaturan_kapasitas (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        kapasitas_harian_kg DOUBLE PRECISION,
        diperbarui_pada TEXT NOT NULL
      )
    `);

    await client.query(
      `INSERT INTO pengaturan_kapasitas (id, kapasitas_harian_kg, diperbarui_pada)
       VALUES (1, NULL, $1)
       ON CONFLICT (id) DO NOTHING`,
      [new Date().toISOString()]
    );

    
    const { rows: userCountRows } = await client.query('SELECT COUNT(*)::int AS total FROM users');
    if (userCountRows[0].total === 0) {
      const now = new Date().toISOString();
      await client.query(
        `INSERT INTO users (
          name, email, password, role, no_hp, alamat, lokasi,
          pin_lokasi_maps, provinsi, kota, kecamatan, desa,
          jam_antar_default, dibuat_pada
        ) VALUES
          ($1, $2, $3, 'user', '628123456789', 'Jl. Sukabirus No. 12', 'Dayeuhkolot, Kabupaten Bandung, Jawa Barat', '-6.9730, 107.6300', 'Jawa Barat', 'Kabupaten Bandung', 'Dayeuhkolot', 'Dayeuhkolot', '16:00', $7),
          ($4, $5, $6, 'merchant', '628987654321', 'Jl. Telekomunikasi No. 1', 'Dayeuhkolot, Kabupaten Bandung, Jawa Barat', '-6.9740, 107.6315', 'Jawa Barat', 'Kabupaten Bandung', 'Dayeuhkolot', 'Sukapura', '16:00', $7)`,
        ['Demo User', 'user@test.com', '123', 'Demo Merchant', 'merchant@test.com', '123', now]
      );
    }

   
    await client.query(`
      INSERT INTO laundry (id, nama, lokasi, jam_operasional, latitude, longitude)
      VALUES (
        1,
        'Laundry Lauza',
        'Jl. Batununggal Indah Raya No.172, Batununggal, Kec. Bandung Kidul, Kota Bandung, Jawa Barat 40266',
        '08.00 - 20.00',
        -6.9578,
        107.6334
      )
      ON CONFLICT (id) DO NOTHING
    `);

    await client.query(`
      INSERT INTO layanan_laundry (id, laundry_id, nama, harga_per_kg, estimasi)
      VALUES
        (1, 1, 'Cuci Kiloan', 7000, '2 hari'),
        (2, 1, 'Cuci Setrika', 10000, '2 hari')
      ON CONFLICT (id) DO NOTHING
    `);

 
    await client.query(`SELECT setval(pg_get_serial_sequence('laundry', 'id'), COALESCE((SELECT MAX(id) FROM laundry), 1), true)`);
    await client.query(`SELECT setval(pg_get_serial_sequence('layanan_laundry', 'id'), COALESCE((SELECT MAX(id) FROM layanan_laundry), 1), true)`);

    await client.query('COMMIT');
    console.log('[PostgreSQL] Migrasi tabel & seeding data awal berhasil.');
  } catch (err) {
    await client.query('ROLLBACK');
    console.error('[PostgreSQL] Gagal menjalankan migrasi database:', err.message);
    throw err;
  } finally {
    client.release();
  }
}

module.exports = {
  isPostgres: true,
  NAMA_FILE: 'PostgreSQL (Neon)',
  pool,
  query: (text, params) => pool.query(text, params),
  getClient: () => pool.connect(),
  initDatabase,
  close: () => pool.end(),
};