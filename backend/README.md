# Luvo Backend

REST API untuk katalog, detail mitra, dan pengelolaan pesanan Luvo.

- **Teknologi:** Node.js (versi 22.5 atau lebih baru) dan Express.
- **Database:** SQLite bawaan Node (`node:sqlite`), disimpan di file `luvo.db`. File ini dibuat otomatis saat server pertama kali jalan.

## Menjalankan server

```bash
cd backend
npm install
npm start
```

Server berjalan di `http://localhost:3000`.

Setiap request yang masuk tercatat di terminal. Saat ada pesanan baru, detailnya tampil seperti ini:

```
[17:07:59] === PESANAN BARU MASUK ===
[17:07:59]    Nomor    : #1
[17:07:59]    Pelanggan: Budi Santoso
[17:07:59]    Layanan  : Cuci Kiloan 4 kg
[17:07:59]    TOTAL    : Rp27.000
[17:07:59]    Status   : Menunggu Konfirmasi mitra
[17:07:59] OK POST /api/pesanan -> 201 (183ms)
```

Kalau tidak ada baris apa pun yang muncul saat menekan Kirim Pesanan, berarti request belum sampai ke server. Periksa lagi nilai `API_URL`.

Database bisa diganti lewat `DB_FILE`, misalnya `DB_FILE=uji.db npm start`.

## Membuka akses lewat Cloudflare Tunnel

Biarkan server tetap menyala, lalu buka terminal **baru**:

```bash
cd backend
npm run tunnel
```

Di output akan muncul alamat seperti `https://xxxx-xxxx.trycloudflare.com`. Alamat ini berubah setiap kali tunnel dijalankan ulang.

Jalankan aplikasi Flutter dengan alamat tersebut:

```bash
flutter run --dart-define=API_URL=https://xxxx-xxxx.trycloudflare.com
```

Kalau `--dart-define` tidak diisi, aplikasi memakai `http://10.0.2.2:3000`. Alamat ini adalah `localhost` laptop jika dilihat dari emulator Android.

## Endpoint

| Method | Endpoint | Keterangan |
|---|---|---|
| GET | `/api/laundry` | Membaca seluruh mitra dan layanan dari SQLite |
| GET | `/api/laundry/:id` | Membaca satu mitra dan layanan berdasarkan ID |
| GET | `/` | Cek server hidup |
| GET | `/api/pesanan` | Daftar semua pesanan (terbaru di atas) |
| GET | `/api/pesanan/:id` | Detail satu pesanan |
| POST | `/api/pesanan` | Membuat pesanan baru |
| PATCH | `/api/pesanan/:id/status` | Terima atau tolak pesanan |

### Contoh body `POST /api/pesanan`

```json
{
  "namaPelanggan": "Dina",
  "alamat": "Jl. Sukabirus No. 12",
  "jarakKm": 1.5,
  "layanan": { "nama": "Cuci Setrika", "hargaPerKg": 8000, "deskripsi": "", "estimasi": "2 hari" },
  "beratKg": 3.5,
  "catatan": "Pisahkan pakaian putih",
  "tanggalJemput": "2026-11-20",
  "jamJemput": "08.00 - 10.00",
  "jamAntar": "16:00"
}
```

Biaya layanan, biaya antar-jemput (Rp2.000/km), dan total harga dihitung ulang di server. Jadi harga tidak bisa dimanipulasi dari aplikasi.

### Contoh body `PATCH /api/pesanan/:id/status`

```json
{ "status": "ditolak", "alasanTolak": "Kapasitas penuh hari ini" }
```

Nilai `status` yang diterima: `diterima` atau `ditolak`. Pesanan hanya bisa diproses satu kali.

### Format error

Semua error dikembalikan dalam bentuk `{ "pesan": "..." }` dengan kode status berikut:

| Kode | Arti |
|---|---|
| `400` | Data tidak valid |
| `404` | Data tidak ditemukan |
| `409` | Pesanan sudah diproses |
| `500` | Kesalahan server |
