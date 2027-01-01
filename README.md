# LUVO — Laundry Finder

Aplikasi Android untuk melihat layanan, memesan, dan memantau pesanan laundry. MVP menggunakan satu mitra.

Repository: [IlhamAlifAryasatya/Luvo_Private](https://github.com/IlhamAlifAryasatya/Luvo_Private)

## Fitur Utama

- **Beranda Pelanggan** - Membuka formulir pemesanan, daftar layanan dan harga, serta lokasi mitra.
- **Detail Laundry** — Melihat informasi mitra, layanan, harga, jam operasional, dan lokasi.
- **Google Maps** - Membuka lokasi laundry dari Beranda atau halaman detail di Android.
- **Pemesanan Laundry** — Membuat pesanan dengan memilih layanan dan menambahkan catatan.
- **Manajemen Pesanan** — Mitra dapat menerima atau menolak pesanan serta memperbarui status pengerjaan.
- **Order Tracking** — Memantau status pesanan dan melihat riwayat pemesanan.
- **Notifikasi** — Mendapatkan pemberitahuan terkait konfirmasi dan perubahan status pesanan.
- **Role-based Access** — Memisahkan akses pelanggan dan mitra laundry.
- **Camera & File Upload** — Mendukung pengambilan dan pemilihan foto untuk dokumentasi pesanan.

## Tech Stack

- **Framework:** Flutter
- **Language:** Dart
- **API:** REST API
- **Maps:** Google Maps

## Menjalankan Katalog

1. Siapkan Node.js 24 atau 26, Flutter SDK dan perangkat atau emulator Android.
2. Jalankan `flutter pub get`.
3. Jalankan server dengan `npm ci` dan `npm start` di folder `backend`. Dari folder proyek, jalankan `flutter run`. Emulator Android memakai `http://10.0.2.2:3000` secara default.
4. Masuk sebagai pelanggan. Beranda menampilkan layanan, harga per kg, dan estimasi dari server. Ketuk layanan atau **Lihat layanan & harga** untuk membuka Detail Laundry. Pilih **Buat Pesanan** untuk membuka formulir.
5. Ketuk **Lokasi mitra** di Beranda atau **Buka di Google Maps** di Detail Laundry. Android membuka Google Maps atau browser melalui tautan HTTPS. Jika koordinat belum diisi, Maps memakai alamat dari server.

## Integrasi REST Katalog

Untuk perangkat fisik atau server lain, tentukan URL dasar backend yang juga dipakai untuk autentikasi dan pesanan.

```sh
flutter run --dart-define=API_URL=https://api.example.com
```

`GET /api/laundry` mengembalikan array mitra beserta layanan. `GET /api/laundry/:id` mengembalikan satu objek dengan format yang sama atau HTTP 404 jika mitra tidak ditemukan. Kedua endpoint membaca SQLite. Contoh respons katalog dengan koordinat ilustratif:

```json
[
  {
    "id": 1,
    "nama": "Laundry Contoh",
    "lokasi": "Alamat mitra",
    "jam_operasional": "08.00 - 20.00",
    "latitude": -6.9,
    "longitude": 107.6,
    "layanan": [
      {
        "nama": "Cuci Kiloan",
        "harga": "Rp7.000/kg",
        "estimasi": "2 hari"
      }
    ]
  }
]
```

`latitude` dan `longitude` diisi sebagai pasangan koordinat mitra. Jika salah satunya kosong, peta memakai nama dan alamat. Jika request gagal, aplikasi menampilkan aksi **Coba lagi**.

Formulir saat ini menghitung harga per kilogram. Untuk layanan yang bisa dipesan, gunakan format seperti Rp7.000/kg pada field harga.

## Struktur Katalog

| Lokasi | Tanggung jawab |
| --- | --- |
| `lib/models/laundry.dart` | Model laundry, layanan, dan pemetaan JSON |
| `lib/data/katalog_laundry_repository.dart` | Klien REST untuk katalog dan detail |
| `lib/pages/dashboard_page.dart` | Informasi mitra dan pintasan pemesanan, detail, serta lokasi |
| `lib/pages/katalog_laundry_page.dart` | Halaman daftar mitra yang memakai repository yang sama |
| `lib/pages/detail_laundry_page.dart` | Profil mitra, daftar layanan, dan tombol Google Maps |
| `android/app/src/main/kotlin/com/example/luvo/MainActivity.kt` | Membuka lokasi di Google Maps melalui Android |

## Backend dan pengujian

Endpoint Express berada di `backend/server.js`. Skema SQLite dan data awal berada di `backend/database.js`. Data awal Laundry Lauza menggunakan alamat di Bandung. Isi kedua koordinat di tabel `laundry` untuk membuka titik yang sudah diverifikasi.

Jalankan dari root proyek setelah memasang dependensi. Tes API menggunakan SQLite di memori.

```sh
npm --prefix backend test
flutter analyze
flutter test
```

## License

Not specified.
