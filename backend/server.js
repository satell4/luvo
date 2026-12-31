const fs = require('fs');
const path = require('path');
const express = require('express');
const multer = require('multer');
const db = require('./database');

const PORT = process.env.PORT || 3000;
const TARIF_ANTAR_JEMPUT_PER_KM = 2000;
const BATAS_PENCARIAN_TANGGAL = 7;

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


const UPLOAD_DIR = path.join(__dirname, 'uploads');
if (!fs.existsSync(UPLOAD_DIR)) {
  fs.mkdirSync(UPLOAD_DIR, { recursive: true });
}


const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, UPLOAD_DIR);
  },
  filename: (req, file, cb) => {
    const ext = path.extname(file.originalname || '').toLowerCase() || '.jpg';
    const safeExt = ['.jpg', '.jpeg', '.png', '.webp'].includes(ext) ? ext : '.jpg';
    cb(null, `pesanan-${req.params.id}-${Date.now()}${safeExt}`);
  },
});

const uploadFoto = multer({
  storage,
  limits: { fileSize: 5 * 1024 * 1024 }, 
  fileFilter: (req, file, cb) => {
    const allowedMime = [
      'image/jpeg',
      'image/jpg',
      'image/png',
      'image/webp',
      'application/octet-stream',
    ];
    const ext = path.extname(file.originalname || '').toLowerCase();
    const allowedExt = ['.jpg', '.jpeg', '.png', '.webp'];

    if (!allowedMime.includes(file.mimetype) || !allowedExt.includes(ext)) {
      const err = new Error('Format file harus berupa gambar (JPG, PNG, atau WEBP)');
      err.statusCode = 400;
      return cb(err);
    }
    cb(null, true);
  },
});

const app = express();

app.use(express.json());
app.use('/uploads', express.static(UPLOAD_DIR));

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


const asyncHandler = (fn) => (req, res, next) =>
  Promise.resolve(fn(req, res, next)).catch(next);

function tanggalHariIniJakarta() {
  return new Intl.DateTimeFormat('en-CA', {
    timeZone: 'Asia/Jakarta',
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
  }).format(new Date());
}

function tanggalValid(tanggal) {
  if (!/^\d{4}-\d{2}-\d{2}$/.test(tanggal || '')) {
    return false;
  }

  const hasil = new Date(`${tanggal}T00:00:00.000Z`);

  return (
    !Number.isNaN(hasil.getTime()) &&
    hasil.toISOString().slice(0, 10) === tanggal
  );
}

function tambahHari(tanggal, jumlahHari) {
  const hasil = new Date(`${tanggal}T00:00:00.000Z`);

  if (Number.isNaN(hasil.getTime())) {
    throw new Error('Tanggal tidak valid');
  }

  hasil.setUTCDate(hasil.getUTCDate() + jumlahHari);

  return hasil.toISOString().slice(0, 10);
}

function hariEstimasi(teks) {
  const angka = String(teks || '').match(/\d+/g);
  const hasil =
    angka && angka.length > 0 ? Number(angka[angka.length - 1]) : 2;

  return Number.isFinite(hasil) && hasil > 0 ? hasil : 2;
}

function rupiah(angka) {
  return 'Rp' + Number(angka).toLocaleString('id-ID');
}

function parsePositiveId(rawId) {
  if (!/^[1-9]\d*$/.test(String(rawId || ''))) return null;
  const parsed = Number(rawId);
  return Number.isSafeInteger(parsed) ? parsed : null;
}

async function cariPesanan(id) {
  const parsedId = parsePositiveId(id);
  if (!parsedId) return null;
  const { rows } = await db.query('SELECT * FROM pesanan WHERE id = $1', [parsedId]);
  return rows[0] || null;
}

async function cariUserById(id) {
  const parsedId = parsePositiveId(id);
  if (!parsedId) return null;
  const { rows } = await db.query('SELECT * FROM users WHERE id = $1', [parsedId]);
  return rows[0] || null;
}

async function cariUserByEmail(email) {
  const { rows } = await db.query('SELECT * FROM users WHERE email = $1', [email]);
  return rows[0] || null;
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

function keJson(baris) {
  const tambahanHari = Number(baris.tambahan_estimasi_hari || 0);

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
    beratAkhirKg: baris.berat_akhir_kg,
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
    tambahanEstimasiHari: tambahanHari,
    fotoDokumentasiUrl: baris.foto_dokumentasi_url || '',
    overload: tambahanHari > 0,
    pesanOverload:
      tambahanHari > 0
        ? `Estimasi penyelesaian bertambah ${tambahanHari} hari karena kapasitas laundry.`
        : '',
  };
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

async function catatRiwayat(client, pesananId, status, keterangan = '') {
  await client.query(
    `INSERT INTO riwayat_status_pesanan (
      pesanan_id,
      status,
      keterangan,
      dibuat_pada
    ) VALUES ($1, $2, $3, $4)`,
    [pesananId, status, keterangan, new Date().toISOString()]
  );
}

async function ambilRingkasanKapasitas(tanggal, beratTambahan = 0, client = db) {
  const { rows: pengaturanRows } = await client.query(`
    SELECT kapasitas_harian_kg
    FROM pengaturan_kapasitas
    WHERE id = 1
  `);

  const { rows: pemakaianRows } = await client.query(
    `SELECT COALESCE(SUM(berat_kg), 0) AS total
     FROM pesanan
     WHERE tanggal_jemput = $1
     AND status NOT IN ('ditolak', 'dibatalkan')`,
    [tanggal]
  );

  const pengaturan = pengaturanRows[0];
  const pemakaian = pemakaianRows[0];

  const kapasitas =
    pengaturan?.kapasitas_harian_kg == null
      ? null
      : Number(pengaturan.kapasitas_harian_kg);

  const terpakai = Number(pemakaian?.total || 0);
  const tambahan = Math.max(0, Number(beratTambahan) || 0);
  const proyeksi = terpakai + tambahan;

  const sisa = kapasitas == null ? null : Math.max(0, kapasitas - terpakai);

  const slotTersedia = kapasitas == null || terpakai < kapasitas;
  const overload = kapasitas != null && proyeksi > kapasitas;

  const kelebihan =
    kapasitas == null ? 0 : Math.max(0, proyeksi - kapasitas);

  const tambahanHari =
    kapasitas != null && kapasitas > 0 && overload
      ? Math.ceil(kelebihan / kapasitas)
      : 0;

  return {
    tanggal,
    kapasitasHarianKg: kapasitas,
    terpakaiKg: terpakai,
    sisaKg: sisa,
    slotTersedia,
    overload,
    proyeksiKg: proyeksi,
    kelebihanKg: kelebihan,
    tambahanEstimasiHari: tambahanHari,
  };
}

async function cariTanggalAlternatif(tanggalMulai, beratKg, client = db) {
  for (let i = 1; i <= BATAS_PENCARIAN_TANGGAL; i++) {
    const tanggal = tambahHari(tanggalMulai, i);
    const kapasitas = await ambilRingkasanKapasitas(tanggal, beratKg, client);

    if (kapasitas.slotTersedia && !kapasitas.overload) {
      return tanggal;
    }
  }

  return null;
}

async function buatInformasiOverload(data, kapasitas, client = db) {
  const estimasiDasar = hariEstimasi(data.layanan.estimasi);
  const estimasiTambahHari = kapasitas.tambahanEstimasiHari;

  const estimasiSelesai = tambahHari(
    kapasitas.tanggal,
    estimasiDasar + estimasiTambahHari
  );

  const tanggalAlternatif = await cariTanggalAlternatif(
    kapasitas.tanggal,
    Number(data.beratKg),
    client
  );

  const estimasiTanggalAlternatif = tanggalAlternatif
    ? tambahHari(tanggalAlternatif, estimasiDasar)
    : null;

  return {
    pesan:
      'Kapasitas harian akan terlampaui. Silakan pilih penyesuaian yang tersedia.',
    perluPersetujuan: true,
    kapasitas,
    opsiPenyesuaian: {
      tambahEstimasi: {
        tambahanEstimasiHari: estimasiTambahHari,
        estimasiSelesai,
      },
      geserJadwal: tanggalAlternatif
        ? {
            tanggalJemput: tanggalAlternatif,
            estimasiSelesai: estimasiTanggalAlternatif,
          }
        : null,
    },
  };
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

  if (Number(data.beratKg) > 100) {
    return 'Berat cucian maksimal 100 kg';
  }

  if (!(Number(data.jarakKm) >= 0)) {
    return 'Jarak tidak valid';
  }

  if (!tanggalValid(data.tanggalJemput)) {
    return 'Tanggal penjemputan tidak valid';
  }

  if (!data.jamJemput || !data.jamAntar) {
    return 'Jadwal penjemputan dan pengantaran wajib diisi';
  }

  return null;
}

async function laundryKeJson(laundry) {
  let layanan = [];

  if (db.isPostgres) {
    const { rows } = await db.query(
      `SELECT nama, harga_per_kg, estimasi
       FROM layanan_laundry
       WHERE laundry_id = $1
       ORDER BY id`,
      [laundry.id]
    );
    layanan = rows;
  } else {
    layanan = db
      .prepare(
        `SELECT nama, harga_per_kg, estimasi
         FROM layanan_laundry
         WHERE laundry_id = ?
         ORDER BY id`
      )
      .all(laundry.id);
  }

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
    database: db.NAMA_FILE,
    waktu: new Date().toISOString(),
  });
});



app.post(
  '/api/auth/register',
  asyncHandler(async (req, res) => {
    const data = req.body || {};
    const name = (data.name || '').trim();
    const email = (data.email || '').trim().toLowerCase();
    const password = data.password || '';
    const role = (data.role || 'user').trim();

    if (!name || !email || !password) {
      return res.status(400).json({
        pesan: 'Nama, email, dan password wajib diisi',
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

    if (await cariUserByEmail(email)) {
      return res.status(409).json({
        pesan: 'Email sudah terdaftar',
      });
    }

    const { rows } = await db.query(
      `INSERT INTO users (
        name, email, password, role, no_hp, alamat, lokasi,
        pin_lokasi_maps, provinsi, kota, kecamatan, desa,
        jam_antar_default, dibuat_pada
      ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14)
      RETURNING *`,
      [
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
        data.jamAntarDefault || '16:00',
        new Date().toISOString(),
      ]
    );

    res.status(201).json({
      pesan: 'Registrasi berhasil',
      user: userKeJson(rows[0]),
    });
  })
);

app.post(
  '/api/auth/login',
  asyncHandler(async (req, res) => {
    const email = (req.body?.email || '').trim().toLowerCase();
    const password = req.body?.password || '';

    if (!email || !password) {
      return res.status(400).json({
        pesan: 'Email dan password wajib diisi',
      });
    }

    const { rows } = await db.query(
      'SELECT * FROM users WHERE email = $1 AND password = $2',
      [email, password]
    );
    const user = rows[0];

    if (!user) {
      return res.status(401).json({
        pesan: 'Email atau password salah',
      });
    }

    res.json({
      pesan: 'Login berhasil',
      user: userKeJson(user),
    });
  })
);

app.get(
  '/api/auth/me/:id',
  asyncHandler(async (req, res) => {
    const user = await cariUserById(req.params.id);

    if (!user) {
      return res.status(404).json({
        pesan: 'Pengguna tidak ditemukan',
      });
    }

    res.json(userKeJson(user));
  })
);

app.patch(
  '/api/auth/me/:id/jam-antar',
  asyncHandler(async (req, res) => {
    const user = await cariUserById(req.params.id);
    const jam = req.body?.jamAntarDefault || '16:00';

    if (!user) {
      return res.status(404).json({
        pesan: 'Pengguna tidak ditemukan',
      });
    }

    const { rows } = await db.query(
      'UPDATE users SET jam_antar_default = $1 WHERE id = $2 RETURNING *',
      [jam, user.id]
    );

    res.json({
      pesan: 'Jam pengantaran default berhasil disimpan',
      user: userKeJson(rows[0]),
    });
  })
);

app.patch(
  '/api/auth/jam-antar',
  asyncHandler(async (req, res) => {
    const data = req.body || {};
    let user = null;

    if (data.id) {
      user = await cariUserById(data.id);
    } else if (data.email) {
      user = await cariUserByEmail(data.email.trim().toLowerCase());
    }

    if (!user) {
      return res.status(404).json({
        pesan: 'Pengguna tidak ditemukan',
      });
    }

    const { rows } = await db.query(
      'UPDATE users SET jam_antar_default = $1 WHERE id = $2 RETURNING *',
      [data.jamAntarDefault || '16:00', user.id]
    );

    res.json({
      pesan: 'Jam pengantaran default berhasil disimpan',
      user: userKeJson(rows[0]),
    });
  })
);

app.get(
  '/api/auth/users',
  asyncHandler(async (req, res) => {
    const { rows } = await db.query('SELECT * FROM users ORDER BY id ASC');
    res.json(rows.map(userKeJson));
  })
);


app.get(
  '/api/laundry',
  asyncHandler(async (req, res) => {
    let daftar = [];
    if (db.isPostgres) {
      const { rows } = await db.query('SELECT * FROM laundry ORDER BY id');
      daftar = rows;
    } else {
      daftar = db.prepare('SELECT * FROM laundry ORDER BY id').all();
    }

    const hasil = await Promise.all(daftar.map(laundryKeJson));
    res.json(hasil);
  })
);

app.get(
  '/api/laundry/:id',
  asyncHandler(async (req, res) => {
    const parsedId = parsePositiveId(req.params.id);
    if (!parsedId) {
      return res.status(404).json({ pesan: 'Laundry tidak ditemukan' });
    }

    let laundry = null;
    if (db.isPostgres) {
      const { rows } = await db.query('SELECT * FROM laundry WHERE id = $1', [parsedId]);
      laundry = rows[0];
    } else {
      laundry = db.prepare('SELECT * FROM laundry WHERE id = ?').get(parsedId);
    }

    if (!laundry) {
      return res.status(404).json({
        pesan: 'Laundry tidak ditemukan',
      });
    }

    res.json(await laundryKeJson(laundry));
  })
);



app.get(
  '/api/pesanan/riwayat',
  asyncHandler(async (req, res) => {
    const userId = req.query.userId;

    if (userId !== undefined) {
      const id = Number(userId);
      if (!Number.isSafeInteger(id) || id <= 0) {
        return res.status(400).json({ pesan: 'User ID tidak valid' });
      }

      const { rows } = await db.query(
        'SELECT * FROM pesanan WHERE user_id = $1 ORDER BY id DESC',
        [id]
      );
      return res.json(rows.map(keJson));
    }

    const { rows } = await db.query('SELECT * FROM pesanan ORDER BY id DESC');
    res.json(rows.map(keJson));
  })
);

app.get(
  '/api/pesanan/:id/riwayat',
  asyncHandler(async (req, res) => {
    const pesanan = await cariPesanan(req.params.id);

    if (!pesanan) {
      return res.status(404).json({
        pesan: 'Pesanan tidak ditemukan',
      });
    }

    const { rows } = await db.query(
      `SELECT * FROM riwayat_status_pesanan
       WHERE pesanan_id = $1
       ORDER BY id ASC`,
      [pesanan.id]
    );

    res.json(rows.map(statusKeJson));
  })
);

app.get(
  '/api/pesanan',
  asyncHandler(async (req, res) => {
    const userId = req.query.userId;

    if (userId !== undefined) {
      const id = Number(userId);
      if (!Number.isSafeInteger(id) || id <= 0) {
        return res.status(400).json({ pesan: 'User ID tidak valid' });
      }

      const { rows } = await db.query(
        'SELECT * FROM pesanan WHERE user_id = $1 ORDER BY id DESC',
        [id]
      );
      return res.json(rows.map(keJson));
    }

    const { rows } = await db.query('SELECT * FROM pesanan ORDER BY id DESC');
    res.json(rows.map(keJson));
  })
);

app.get(
  '/api/pesanan/:id',
  asyncHandler(async (req, res) => {
    const pesanan = await cariPesanan(req.params.id);

    if (!pesanan) {
      return res.status(404).json({
        pesan: 'Pesanan tidak ditemukan',
      });
    }

    res.json(keJson(pesanan));
  })
);


app.post(
  '/api/pesanan/:id/dokumentasi',
  uploadFoto.single('foto'),
  asyncHandler(async (req, res) => {
    const pesanan = await cariPesanan(req.params.id);

    if (!pesanan) {
      if (req.file && fs.existsSync(req.file.path)) {
        fs.unlinkSync(req.file.path);
      }
      return res.status(404).json({
        pesan: 'Pesanan tidak ditemukan',
      });
    }

    if (!req.file) {
      return res.status(400).json({
        pesan: 'File foto dokumentasi wajib diunggah (field: foto)',
      });
    }

    const relativeUrl = `/uploads/${req.file.filename}`;
    const fullUrl = `${req.protocol}://${req.get('host')}${relativeUrl}`;

    const client = await db.getClient();
    try {
      await client.query('BEGIN');

      const { rows } = await client.query(
        `UPDATE pesanan
         SET foto_dokumentasi_url = $1
         WHERE id = $2
         RETURNING *`,
        [relativeUrl, pesanan.id]
      );

      await catatRiwayat(
        client,
        pesanan.id,
        pesanan.status,
        'Foto dokumentasi cucian berhasil diunggah mitra.'
      );

      await client.query('COMMIT');

      return res.status(200).json({
        pesan: 'Foto dokumentasi pesanan berhasil diunggah',
        fotoUrl: relativeUrl,
        fullUrl,
        pesanan: keJson(rows[0]),
      });
    } catch (err) {
      await client.query('ROLLBACK');
      if (req.file && fs.existsSync(req.file.path)) {
        fs.unlinkSync(req.file.path);
      }
      throw err;
    } finally {
      client.release();
    }
  })
);

app.post(
  '/api/pesanan',
  asyncHandler(async (req, res) => {
    const data = req.body || {};
    const kesalahan = cekDataPesanan(data);

    if (kesalahan) {
      return res.status(400).json({
        pesan: kesalahan,
      });
    }

    const userId = data.userId == null ? null : Number(data.userId);

    if (userId != null && (!Number.isSafeInteger(userId) || !(await cariUserById(userId)))) {
      return res.status(400).json({
        pesan: 'Pengguna tidak ditemukan',
      });
    }

    const hargaPerKg = Number(data.layanan.hargaPerKg);
    const beratKg = Number(data.beratKg);
    const jarakKm = Number(data.jarakKm);

    const biayaLayanan = Math.round(hargaPerKg * beratKg);
    const biayaAntarJemput = Math.round(TARIF_ANTAR_JEMPUT_PER_KM * jarakKm);

    const setujuOverload = data.setujuOverload === true;
    const pilihanOverload = data.pilihanOverload || 'tambahEstimasi';

    if (!['tambahEstimasi', 'geserJadwal'].includes(pilihanOverload)) {
      return res.status(400).json({
        pesan: 'Pilihan penyesuaian overload tidak valid',
      });
    }

    const client = await db.getClient();

    try {
      await client.query('BEGIN');

      let tanggalJemputFinal = data.tanggalJemput;
      let kapasitas = await ambilRingkasanKapasitas(tanggalJemputFinal, beratKg, client);

      if (!kapasitas.slotTersedia) {
        const tanggalAlternatif = await cariTanggalAlternatif(
          tanggalJemputFinal,
          beratKg,
          client
        );

        await client.query('ROLLBACK');

        return res.status(409).json({
          pesan: 'Slot penjemputan pada tanggal tersebut sudah penuh.',
          slotPenuh: true,
          perluPersetujuan: false,
          tanggalAlternatif,
          kapasitas,
        });
      }

      if (kapasitas.overload && !setujuOverload) {
        const informasi = await buatInformasiOverload(
          { ...data, tanggalJemput: tanggalJemputFinal },
          kapasitas,
          client
        );

        await client.query('ROLLBACK');

        return res.status(409).json(informasi);
      }

      let tambahanHari = 0;
      const estimasiDasar = hariEstimasi(data.layanan.estimasi);

      if (kapasitas.overload && setujuOverload) {
        if (pilihanOverload === 'tambahEstimasi') {
          tambahanHari = kapasitas.tambahanEstimasiHari;
        }

        if (pilihanOverload === 'geserJadwal') {
          const tanggalAlternatif = await cariTanggalAlternatif(
            tanggalJemputFinal,
            beratKg,
            client
          );

          if (!tanggalAlternatif) {
            await client.query('ROLLBACK');

            return res.status(409).json({
              pesan: 'Belum tersedia tanggal alternatif dalam tujuh hari ke depan.',
              slotPenuh: true,
              tanggalAlternatif: null,
            });
          }

          tanggalJemputFinal = tanggalAlternatif;
          kapasitas = await ambilRingkasanKapasitas(tanggalJemputFinal, beratKg, client);

          if (!kapasitas.slotTersedia || kapasitas.overload) {
            await client.query('ROLLBACK');

            return res.status(409).json({
              pesan:
                'Kapasitas pada tanggal alternatif sudah berubah. Silakan periksa kembali jadwal.',
              kapasitas,
            });
          }
        }
      }

      const estimasiSelesai = tambahHari(
        tanggalJemputFinal,
        estimasiDasar + tambahanHari
      );

      const { rows } = await client.query(
        `INSERT INTO pesanan (
          nama_pelanggan,
          alamat,
          jarak_km,
          layanan,
          deskripsi_layanan,
          estimasi_layanan,
          harga_per_kg,
          berat_kg,
          catatan,
          tanggal_jemput,
          jam_jemput,
          jam_antar,
          biaya_layanan,
          biaya_antar_jemput,
          total_harga,
          status,
          alasan_tolak,
          dibuat_pada,
          user_id,
          estimasi_selesai,
          tambahan_estimasi_hari,
          foto_dokumentasi_url
        ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14, $15, $16, $17, $18, $19, $20, $21, $22)
        RETURNING *`,
        [
          data.namaPelanggan,
          data.alamat,
          jarakKm,
          data.layanan.nama,
          data.layanan.deskripsi || '',
          data.layanan.estimasi || '',
          hargaPerKg,
          beratKg,
          data.catatan || '',
          tanggalJemputFinal,
          data.jamJemput,
          data.jamAntar,
          biayaLayanan,
          biayaAntarJemput,
          biayaLayanan + biayaAntarJemput,
          'menungguKonfirmasi',
          '',
          new Date().toISOString(),
          userId,
          estimasiSelesai,
          tambahanHari,
          '',
        ]
      );

      const tersimpan = rows[0];

      let keteranganAwal = 'Pesanan berhasil dibuat';
      if (tambahanHari > 0) {
        keteranganAwal = `Pelanggan menyetujui penambahan estimasi ${tambahanHari} hari karena overload.`;
      } else if (tanggalJemputFinal !== data.tanggalJemput) {
        keteranganAwal = `Pelanggan menyetujui pemindahan jadwal penjemputan ke ${tanggalJemputFinal} karena overload.`;
      }

      await catatRiwayat(
        client,
        tersimpan.id,
        'menungguKonfirmasi',
        keteranganAwal
      );

      await client.query('COMMIT');

      console.log('');
      console.log('=== PESANAN BARU MASUK ===');
      console.log(`Nomor: #${tersimpan.id}`);
      console.log(`Pelanggan: ${tersimpan.nama_pelanggan}`);
      console.log(`Layanan: ${tersimpan.layanan}`);
      console.log(`Berat: ${tersimpan.berat_kg} kg`);
      console.log(`Tanggal jemput: ${tersimpan.tanggal_jemput}`);
      console.log(`Estimasi selesai: ${tersimpan.estimasi_selesai}`);
      console.log(`Tambahan estimasi: ${tersimpan.tambahan_estimasi_hari} hari`);
      console.log(`Total: ${rupiah(tersimpan.total_harga)}`);
      console.log('==========================');
      console.log('');

      return res.status(201).json(keJson(tersimpan));
    } catch (error) {
      await client.query('ROLLBACK');
      throw error;
    } finally {
      client.release();
    }
  })
);

app.patch(
  '/api/pesanan/:id/status',
  asyncHandler(async (req, res) => {
    const pesanan = await cariPesanan(req.params.id);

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

    const statusBerikutnya = TRANSISI_STATUS[pesanan.status] || [];

    if (!statusBerikutnya.includes(status)) {
      return res.status(409).json({
        pesan: `Status tidak dapat diubah dari ${pesanan.status} menjadi ${status}`,
      });
    }

    if (status === 'ditolak' && !alasanTolak.trim()) {
      return res.status(400).json({
        pesan: 'Alasan penolakan wajib diisi',
      });
    }

    const client = await db.getClient();

    try {
      await client.query('BEGIN');

      const { rows } = await client.query(
        `UPDATE pesanan
         SET status = $1, alasan_tolak = $2
         WHERE id = $3
         RETURNING *`,
        [status, status === 'ditolak' ? alasanTolak : '', pesanan.id]
      );

      const catatan =
        status === 'ditolak'
          ? `Pesanan ditolak. ${alasanTolak}`
          : keterangan || `Status pesanan diperbarui menjadi ${status}`;

      await catatRiwayat(client, pesanan.id, status, catatan);

      await client.query('COMMIT');

      res.json(keJson(rows[0]));
    } catch (error) {
      await client.query('ROLLBACK');
      throw error;
    } finally {
      client.release();
    }
  })
);

app.patch(
  '/api/pesanan/:id/berat-akhir',
  asyncHandler(async (req, res) => {
    const pesanan = await cariPesanan(req.params.id);

    if (!pesanan) {
      return res.status(404).json({
        pesan: 'Pesanan tidak ditemukan',
      });
    }

    if (!['diterima', 'dijemput'].includes(pesanan.status)) {
      return res.status(409).json({
        pesan:
          'Berat akhir hanya bisa diisi setelah pesanan diterima dan sebelum dikerjakan',
      });
    }

    const beratAkhirKg = Number(req.body?.beratAkhirKg);

    if (!(beratAkhirKg > 0) || beratAkhirKg > 100) {
      return res.status(400).json({
        pesan: 'Berat akhir harus lebih dari 0 dan maksimal 100 kg',
      });
    }

    const biayaLayanan = Math.round(pesanan.harga_per_kg * beratAkhirKg);
    const totalHarga = biayaLayanan + pesanan.biaya_antar_jemput;

    const client = await db.getClient();

    try {
      await client.query('BEGIN');

      const { rows } = await client.query(
        `UPDATE pesanan
         SET berat_akhir_kg = $1, biaya_layanan = $2, total_harga = $3
         WHERE id = $4
         RETURNING *`,
        [beratAkhirKg, biayaLayanan, totalHarga, pesanan.id]
      );

      await catatRiwayat(
        client,
        pesanan.id,
        pesanan.status,
        `Cucian ditimbang ${beratAkhirKg} kg. Harga akhir ${rupiah(totalHarga)}`
      );

      await client.query('COMMIT');

      res.json(keJson(rows[0]));
    } catch (error) {
      await client.query('ROLLBACK');
      throw error;
    } finally {
      client.release();
    }
  })
);



app.get(
  '/api/kapasitas',
  asyncHandler(async (req, res) => {
    const tanggal = req.query.tanggal || tanggalHariIniJakarta();
    const beratKg = Number(req.query.beratKg || 0);

    if (!tanggalValid(tanggal)) {
      return res.status(400).json({
        pesan: 'Format tanggal harus YYYY-MM-DD',
      });
    }

    if (!Number.isFinite(beratKg) || beratKg < 0) {
      return res.status(400).json({
        pesan: 'Berat tambahan tidak valid',
      });
    }

    res.json(await ambilRingkasanKapasitas(tanggal, beratKg));
  })
);

app.patch(
  '/api/kapasitas',
  asyncHandler(async (req, res) => {
    const kapasitas = Number(req.body?.kapasitasHarianKg);

    if (!Number.isFinite(kapasitas) || kapasitas < 0) {
      return res.status(400).json({
        pesan: 'Kapasitas harian tidak boleh negatif',
      });
    }

    await db.query(
      `UPDATE pengaturan_kapasitas
       SET kapasitas_harian_kg = $1, diperbarui_pada = $2
       WHERE id = 1`,
      [kapasitas, new Date().toISOString()]
    );

    res.json({
      pesan: 'Kapasitas harian berhasil diperbarui',
      kapasitasHarianKg: kapasitas,
    });
  })
);


app.use((req, res) => {
  res.status(404).json({
    pesan: 'Endpoint tidak ditemukan',
  });
});

app.use((error, req, res, next) => {
  if (error instanceof multer.MulterError) {
    if (error.code === 'LIMIT_FILE_SIZE') {
      return res.status(400).json({
        pesan: 'Ukuran file foto maksimal 5 MB',
      });
    }
    return res.status(400).json({
      pesan: `Gagal mengunggah file: ${error.message}`,
    });
  }

  if (error.statusCode) {
    return res.status(error.statusCode).json({
      pesan: error.message,
    });
  }

  if (error.type === 'entity.parse.failed') {
    return res.status(400).json({
      pesan: 'Format JSON tidak valid',
    });
  }

  console.error('[Server Error]:', error);

  res.status(500).json({
    pesan: 'Terjadi kesalahan pada server',
  });
});

module.exports = app;

if (require.main === module) {
  db.initDatabase()
    .then(() => {
      app.listen(PORT, () => {
        console.log('');
        console.log('========================================');
        console.log('  Luvo API siap berjalan');
        console.log(`  Alamat   : http://localhost:${PORT}`);
        console.log(`  Database : ${db.NAMA_FILE}`);
        console.log('========================================');
        console.log('');
      });
    })
    .catch((err) => {
      console.error('Gagal menghubungkan server ke PostgreSQL:', err.message);
      process.exit(1);
    });
}