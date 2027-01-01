const express = require('express');
const { timingSafeEqual } = require('node:crypto');
const db = require('./database');
const notifikasi = require('./notifikasi');
const auth = require('./auth');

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

app.use('/api/notifikasi', auth.wajibLogin, notifikasi.router);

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

  return !Number.isNaN(hasil.getTime()) &&
      hasil.toISOString().slice(0, 10) === tanggal;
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
  const hasil = angka && angka.length > 0
      ? Number(angka[angka.length - 1])
      : 2;

  return Number.isFinite(hasil) && hasil > 0 ? hasil : 2;
}

function rupiah(angka) {
  return 'Rp' + Number(angka).toLocaleString('id-ID');
}

function cariPesanan(id) {
  return db.prepare(
    'SELECT * FROM pesanan WHERE id = ?'
  ).get(id);
}

function cariUserById(id) {
  return db.prepare(
    'SELECT * FROM users WHERE id = ?'
  ).get(id);
}

function cariUserByEmail(email) {
  return db.prepare(
    'SELECT * FROM users WHERE email = ?'
  ).get(email);
}

function pinValid(pin) {
  if (!pin) return true;
  if (typeof pin !== 'string' ||
      !/^\s*-?\d{1,2}(\.\d+)?\s*,\s*-?\d{1,3}(\.\d+)?\s*$/.test(pin)) return false;
  const parts = pin.split(',').map(Number);
  return parts.length === 2 && parts.every(Number.isFinite) &&
    Math.abs(parts[0]) <= 90 && Math.abs(parts[1]) <= 180;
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
  const tambahanHari = Number(
    baris.tambahan_estimasi_hari || 0
  );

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
    overload: tambahanHari > 0,
    pesanOverload: tambahanHari > 0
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

function catatRiwayat(pesananId, status, keterangan = '') {
  db.prepare(`
    INSERT INTO riwayat_status_pesanan (
      pesanan_id,
      status,
      keterangan,
      dibuat_pada
    ) VALUES (?, ?, ?, ?)
  `).run(
    pesananId,
    status,
    keterangan,
    new Date().toISOString()
  );
}

function ambilRingkasanKapasitas(tanggal, beratTambahan = 0) {
  const pengaturan = db.prepare(`
    SELECT kapasitas_harian_kg
    FROM pengaturan_kapasitas
    WHERE id = 1
  `).get();

  const pemakaian = db.prepare(`
    SELECT COALESCE(SUM(berat_kg), 0) AS total
    FROM pesanan
    WHERE tanggal_jemput = ?
    AND status NOT IN ('ditolak', 'dibatalkan')
  `).get(tanggal);

  const kapasitas = pengaturan?.kapasitas_harian_kg == null
      ? null
      : Number(pengaturan.kapasitas_harian_kg);

  const terpakai = Number(pemakaian.total || 0);
  const tambahan = Math.max(0, Number(beratTambahan) || 0);
  const proyeksi = terpakai + tambahan;

  const sisa = kapasitas == null
      ? null
      : Math.max(0, kapasitas - terpakai);

  const slotTersedia = kapasitas == null || terpakai < kapasitas;
  const overload = kapasitas != null && proyeksi > kapasitas;

  const kelebihan = kapasitas == null
      ? 0
      : Math.max(0, proyeksi - kapasitas);

  const tambahanHari = kapasitas != null &&
      kapasitas > 0 &&
      overload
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

function cariTanggalAlternatif(tanggalMulai, beratKg) {
  for (let i = 1; i <= BATAS_PENCARIAN_TANGGAL; i++) {
    const tanggal = tambahHari(tanggalMulai, i);
    const kapasitas = ambilRingkasanKapasitas(
      tanggal,
      beratKg
    );

    if (kapasitas.slotTersedia && !kapasitas.overload) {
      return tanggal;
    }
  }

  return null;
}

function buatInformasiOverload(data, kapasitas) {
  const estimasiDasar = hariEstimasi(
    data.layanan.estimasi
  );

  const estimasiTambahHari = kapasitas.tambahanEstimasiHari;

  const estimasiSelesai = tambahHari(
    kapasitas.tanggal,
    estimasiDasar + estimasiTambahHari
  );

  const tanggalAlternatif = cariTanggalAlternatif(
    kapasitas.tanggal,
    Number(data.beratKg)
  );

  const estimasiTanggalAlternatif = tanggalAlternatif
      ? tambahHari(tanggalAlternatif, estimasiDasar)
      : null;

  return {
    pesan: 'Kapasitas harian akan terlampaui. Silakan pilih penyesuaian yang tersedia.',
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
  const name = typeof data.name === 'string' ? data.name.trim() : '';
  const email = typeof data.email === 'string' ? data.email.trim().toLowerCase() : '';
  const password = typeof data.password === 'string' ? data.password : '';
  const role = typeof data.role === 'string' ? data.role.trim() : '';

  if (!name || !email || !password) {
    return res.status(400).json({
      pesan: 'Nama, email, dan password wajib diisi',
    });
  }

  if (name.length > 80 || email.length > 254 || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
    return res.status(400).json({
      pesan: 'Format email tidak valid',
    });
  }

  if (password.length < 8 || password.length > 128 || !/[A-Z]/.test(password) || !/[a-z]/.test(password) || !/[^A-Za-z0-9]/.test(password)) {
    return res.status(400).json({ pesan: 'Password minimal 8 karakter, huruf besar, kecil, dan simbol' });
  }

  if (!['user', 'merchant'].includes(role)) {
    return res.status(400).json({
      pesan: 'Role pengguna tidak valid',
    });
  }
  if (role === 'merchant') {
    const expected = process.env.MERCHANT_INVITE_CODE || '';
    const supplied = typeof data.merchantCode === 'string' ? data.merchantCode : '';
    const a = Buffer.from(expected);
    const b = Buffer.from(supplied);
    if (a.length < 16 || a.length !== b.length || !timingSafeEqual(a, b)) {
      return res.status(403).json({ pesan: 'Kode pendaftaran mitra tidak valid' });
    }
  }

  const profil = ['noHp', 'alamat', 'lokasi', 'pinLokasiMaps', 'provinsi', 'kota', 'kecamatan', 'desa'];
  if (profil.some(field => data[field] != null &&
      (typeof data[field] !== 'string' || data[field].length > 300))) {
    return res.status(400).json({ pesan: 'Data profil tidak valid' });
  }
  if (!pinValid(data.pinLokasiMaps) ||
      (data.noHp && !/^62\d{9,12}$/.test(data.noHp))) {
    return res.status(400).json({ pesan: 'Nomor HP atau pin lokasi tidak valid' });
  }

  if (cariUserByEmail(email)) {
    return res.status(409).json({
      pesan: 'Email sudah terdaftar',
    });
  }

  const hasil = db.prepare(`
    INSERT INTO users (
      name, email, password, role, no_hp, alamat, lokasi,
      pin_lokasi_maps, provinsi, kota, kecamatan, desa,
      jam_antar_default, dibuat_pada
    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
  `).run(
    name,
    email,
    auth.passwordHash(password),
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
    new Date().toISOString()
  );

  res.status(201).json({
    pesan: 'Registrasi berhasil',
    user: userKeJson(cariUserById(hasil.lastInsertRowid)),
    token: auth.buatSesi(Number(hasil.lastInsertRowid)),
  });
});

app.post('/api/auth/login', (req, res) => {
  const email = typeof req.body?.email === 'string' ? req.body.email.trim().toLowerCase() : '';
  const password = typeof req.body?.password === 'string' ? req.body.password : '';

  if (!email || !password) {
    return res.status(400).json({
      pesan: 'Email dan password wajib diisi',
    });
  }

  if (email.length > 254 || password.length > 128) {
    return res.status(400).json({ pesan: 'Input login terlalu panjang' });
  }

  const user = cariUserByEmail(email);

  if (!user || !auth.passwordCocok(password, user.password)) {
    return res.status(401).json({
      pesan: 'Email atau password salah',
    });
  }

  res.json({
    pesan: 'Login berhasil',
    user: userKeJson(user),
    token: auth.buatSesi(user.id),
  });
});

app.get('/api/auth/me', auth.wajibLogin, (req, res) => {
  res.json(userKeJson(req.user));
});

app.patch('/api/auth/me', auth.wajibLogin, (req, res) => {
  const data = req.body || {};
  const jam = data.jamAntarDefault ?? req.user.jam_antar_default;
  if (!/^([01]\d|2[0-3]):[0-5]\d$/.test(jam)) {
    return res.status(400).json({ pesan: 'Jam pengantaran harus HH:mm' });
  }
  const fields = ['noHp', 'alamat', 'lokasi', 'pinLokasiMaps', 'provinsi', 'kota', 'kecamatan', 'desa'];
  if (fields.some(field => data[field] != null &&
      (typeof data[field] !== 'string' || data[field].length > 300))) {
    return res.status(400).json({ pesan: 'Data profil tidak valid' });
  }
  if (!pinValid(data.pinLokasiMaps) ||
      (data.noHp && !/^62\d{9,12}$/.test(data.noHp))) {
    return res.status(400).json({ pesan: 'Nomor HP atau pin lokasi tidak valid' });
  }
  db.prepare(`UPDATE users SET no_hp = ?, alamat = ?, lokasi = ?, pin_lokasi_maps = ?,
    provinsi = ?, kota = ?, kecamatan = ?, desa = ?, jam_antar_default = ? WHERE id = ?`)
    .run(data.noHp ?? req.user.no_hp, data.alamat ?? req.user.alamat,
      data.lokasi ?? req.user.lokasi, data.pinLokasiMaps ?? req.user.pin_lokasi_maps,
      data.provinsi ?? req.user.provinsi, data.kota ?? req.user.kota,
      data.kecamatan ?? req.user.kecamatan, data.desa ?? req.user.desa,
      jam, req.user.id);
  res.json({ user: userKeJson(cariUserById(req.user.id)) });
});

app.post('/api/auth/logout', auth.wajibLogin, (req, res) => {
  db.prepare('DELETE FROM sesi WHERE token_hash = ?').run(auth.hash(req.get('authorization').slice(7)));
  res.json({ berhasil: true });
});

app.get('/api/laundry', (req, res) => {
  const daftar = db.prepare(`
    SELECT * FROM laundry ORDER BY id
  `).all();

  res.json(daftar.map(laundryKeJson));
});

app.get('/api/laundry/:id', (req, res) => {
  if (!/^[1-9]\d*$/.test(req.params.id) || !Number.isSafeInteger(Number(req.params.id))) {
    return res.status(404).json({ pesan: 'Laundry tidak ditemukan' });
  }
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

app.use('/api/pesanan', auth.wajibLogin);
app.use('/api/kapasitas', auth.wajibLogin);

app.get('/api/pesanan/riwayat', (req, res) => {
  const daftar = req.user.role === 'merchant'
    ? db.prepare('SELECT * FROM pesanan ORDER BY id DESC').all()
    : db.prepare('SELECT * FROM pesanan WHERE user_id = ? ORDER BY id DESC').all(req.user.id);

  res.json(daftar.map(keJson));
});

app.get('/api/pesanan/:id/riwayat', (req, res) => {
  const pesanan = cariPesanan(req.params.id);

  if (!pesanan) {
    return res.status(404).json({
      pesan: 'Pesanan tidak ditemukan',
    });
  }

  if (req.user.role !== 'merchant' && pesanan.user_id !== req.user.id) {
    return res.status(403).json({ pesan: 'Akses tidak diizinkan' });
  }

  const riwayat = db.prepare(`
    SELECT * FROM riwayat_status_pesanan
    WHERE pesanan_id = ?
    ORDER BY id ASC
  `).all(pesanan.id);

  res.json(riwayat.map(statusKeJson));
});

app.get('/api/pesanan', (req, res) => {
  const daftar = req.user.role === 'merchant'
    ? db.prepare('SELECT * FROM pesanan ORDER BY id DESC').all()
    : db.prepare('SELECT * FROM pesanan WHERE user_id = ? ORDER BY id DESC').all(req.user.id);

  res.json(daftar.map(keJson));
});

app.get('/api/pesanan/:id', (req, res) => {
  const pesanan = cariPesanan(req.params.id);

  if (!pesanan) {
    return res.status(404).json({
      pesan: 'Pesanan tidak ditemukan',
    });
  }

  if (req.user.role !== 'merchant' && pesanan.user_id !== req.user.id) {
    return res.status(403).json({ pesan: 'Akses tidak diizinkan' });
  }

  res.json(keJson(pesanan));
});

app.post('/api/pesanan', auth.wajibRole('user'), (req, res) => {
  const data = req.body || {};
  const kesalahan = cekDataPesanan(data);

  if (kesalahan) {
    return res.status(400).json({
      pesan: kesalahan,
    });
  }

  const userId = req.user.id;

  const hargaPerKg = Number(data.layanan.hargaPerKg);
  const beratKg = Number(data.beratKg);
  const jarakKm = Number(data.jarakKm);

  const biayaLayanan = Math.round(hargaPerKg * beratKg);
  const biayaAntarJemput = Math.round(
    TARIF_ANTAR_JEMPUT_PER_KM * jarakKm
  );

  const setujuOverload = data.setujuOverload === true;
  const pilihanOverload = data.pilihanOverload || 'tambahEstimasi';

  if (!['tambahEstimasi', 'geserJadwal'].includes(pilihanOverload)) {
    return res.status(400).json({
      pesan: 'Pilihan penyesuaian overload tidak valid',
    });
  }

  db.exec('BEGIN IMMEDIATE');

  try {
    let tanggalJemputFinal = data.tanggalJemput;

    let kapasitas = ambilRingkasanKapasitas(
      tanggalJemputFinal,
      beratKg
    );

    if (!kapasitas.slotTersedia) {
      const tanggalAlternatif = cariTanggalAlternatif(
        tanggalJemputFinal,
        beratKg
      );

      db.exec('ROLLBACK');

      return res.status(409).json({
        pesan: 'Slot penjemputan pada tanggal tersebut sudah penuh.',
        slotPenuh: true,
        perluPersetujuan: false,
        tanggalAlternatif,
        kapasitas,
      });
    }

    if (kapasitas.overload && !setujuOverload) {
      const informasi = buatInformasiOverload(
        {
          ...data,
          tanggalJemput: tanggalJemputFinal,
        },
        kapasitas
      );

      db.exec('ROLLBACK');

      return res.status(409).json(informasi);
    }

    let tambahanHari = 0;
    let estimasiDasar = hariEstimasi(data.layanan.estimasi);

    if (kapasitas.overload && setujuOverload) {
      if (pilihanOverload === 'tambahEstimasi') {
        tambahanHari = kapasitas.tambahanEstimasiHari;
      }

      if (pilihanOverload === 'geserJadwal') {
        const tanggalAlternatif = cariTanggalAlternatif(
          tanggalJemputFinal,
          beratKg
        );

        if (!tanggalAlternatif) {
          db.exec('ROLLBACK');

          return res.status(409).json({
            pesan: 'Belum tersedia tanggal alternatif dalam tujuh hari ke depan.',
            slotPenuh: true,
            tanggalAlternatif: null,
          });
        }

        tanggalJemputFinal = tanggalAlternatif;

        kapasitas = ambilRingkasanKapasitas(
          tanggalJemputFinal,
          beratKg
        );

        if (!kapasitas.slotTersedia || kapasitas.overload) {
          db.exec('ROLLBACK');

          return res.status(409).json({
            pesan: 'Kapasitas pada tanggal alternatif sudah berubah. Silakan periksa kembali jadwal.',
            kapasitas,
          });
        }
      }
    }

    const estimasiSelesai = tambahHari(
      tanggalJemputFinal,
      estimasiDasar + tambahanHari
    );

    const hasil = db.prepare(`
      INSERT INTO pesanan (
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
        tambahan_estimasi_hari
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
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
      tambahanHari
    );

    const pesananId = Number(hasil.lastInsertRowid);

    let keteranganAwal = 'Pesanan berhasil dibuat';

    if (tambahanHari > 0) {
      keteranganAwal =
          `Pelanggan menyetujui penambahan estimasi ${tambahanHari} hari karena overload.`;
    } else if (tanggalJemputFinal !== data.tanggalJemput) {
      keteranganAwal =
          `Pelanggan menyetujui pemindahan jadwal penjemputan ke ${tanggalJemputFinal} karena overload.`;
    }

    catatRiwayat(
      pesananId,
      'menungguKonfirmasi',
      keteranganAwal
    );

    notifikasi.untukSemuaMitra('Pesanan Baru Masuk',
      `Pesanan #${pesananId} dari ${data.namaPelanggan} menunggu konfirmasi.`,
      'pesananBaru', pesananId);
    notifikasi.buat(userId, 'Pesanan Terkirim',
      `Pesanan #${pesananId} berhasil dikirim dan menunggu konfirmasi mitra.`,
      'konfirmasi', pesananId);

    db.exec('COMMIT');

    const tersimpan = cariPesanan(pesananId);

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
    db.exec('ROLLBACK');
    throw error;
  }
});

app.patch('/api/pesanan/:id/status', auth.wajibRole('merchant'), (req, res) => {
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

  db.exec('BEGIN IMMEDIATE');

  try {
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

    const label = {
      diterima: 'Dikonfirmasi Mitra', dijemput: 'Dijemput',
      sedangDikerjakan: 'Sedang Dikerjakan', siapDiantar: 'Siap Diantar',
      selesai: 'Selesai', ditolak: 'Ditolak', dibatalkan: 'Dibatalkan',
    }[status];
    notifikasi.buat(pesanan.user_id, `Pesanan #${pesanan.id} ${label}`,
      status === 'ditolak' ? `Pesanan ditolak: ${alasanTolak}` :
        `Status pesanan #${pesanan.id} berubah menjadi ${label}.`,
      status === 'ditolak' ? 'ditolak' : status === 'diterima' ? 'konfirmasi' : 'perubahanStatus',
      pesanan.id);

    db.exec('COMMIT');
  } catch (error) {
    db.exec('ROLLBACK');
    throw error;
  }

  res.json(keJson(cariPesanan(pesanan.id)));
});

app.patch('/api/pesanan/:id/berat-akhir', auth.wajibRole('merchant'), (req, res) => {
  const pesanan = cariPesanan(req.params.id);

  if (!pesanan) {
    return res.status(404).json({
      pesan: 'Pesanan tidak ditemukan',
    });
  }

  if (!['diterima', 'dijemput'].includes(pesanan.status)) {
    return res.status(409).json({
      pesan: 'Berat akhir hanya bisa diisi setelah pesanan diterima dan sebelum dikerjakan',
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

  db.exec('BEGIN IMMEDIATE');

  try {
    db.prepare(`
      UPDATE pesanan
      SET berat_akhir_kg = ?, biaya_layanan = ?, total_harga = ?
      WHERE id = ?
    `).run(beratAkhirKg, biayaLayanan, totalHarga, pesanan.id);

    catatRiwayat(
      pesanan.id,
      pesanan.status,
      `Cucian ditimbang ${beratAkhirKg} kg. Harga akhir ${rupiah(totalHarga)}`
    );

    notifikasi.buat(pesanan.user_id, `Harga Akhir Pesanan #${pesanan.id}`,
      `Cucian ditimbang ${beratAkhirKg} kg. Harga akhir ${rupiah(totalHarga)}.`,
      'konfirmasi', pesanan.id);

    db.exec('COMMIT');
  } catch (error) {
    db.exec('ROLLBACK');
    throw error;
  }

  res.json(keJson(cariPesanan(pesanan.id)));
});

app.get('/api/kapasitas', (req, res) => {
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

  res.json(
    ambilRingkasanKapasitas(tanggal, beratKg)
  );
});

app.patch('/api/kapasitas', auth.wajibRole('merchant'), (req, res) => {
  const kapasitas = Number(req.body?.kapasitasHarianKg);

  if (!Number.isFinite(kapasitas) || kapasitas < 0) {
    return res.status(400).json({
      pesan: 'Kapasitas harian tidak boleh negatif',
    });
  }

  db.prepare(`
    UPDATE pengaturan_kapasitas
    SET kapasitas_harian_kg = ?, diperbarui_pada = ?
    WHERE id = 1
  `).run(
    kapasitas,
    new Date().toISOString()
  );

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

app.use((error, req, res, next) => {
  if (error.type === 'entity.parse.failed') {
    return res.status(400).json({
      pesan: 'Format JSON tidak valid',
    });
  }

  console.error(error);

  res.status(500).json({
    pesan: 'Terjadi kesalahan pada server',
  });
});

module.exports = app;

if (require.main === module) app.listen(PORT, () => {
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
