# LUVO — Laundry Finder

Aplikasi Android untuk melihat layanan, memesan, dan memantau pesanan laundry. MVP menggunakan satu mitra.

Repository: [ridanXD/luvo](https://github.com/ridanXD/luvo)

## Fitur Utama

- **Katalog Layanan** - Menampilkan nama layanan, harga, dan estimasi pengerjaan di dashboard pelanggan.
- **Pencarian Katalog** - Mencari berdasarkan nama layanan, nama mitra, atau alamat.
- **Detail Laundry** — Melihat informasi mitra, layanan, harga, jam operasional, dan lokasi.
- **Google Maps** - Membuka lokasi laundry dari halaman detail di Android.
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

1. Siapkan Flutter SDK dan perangkat atau emulator Android.
2. Jalankan `flutter pub get`.
3. Jalankan `flutter run` untuk membuka mode demo satu mitra.
4. Masuk sebagai pelanggan. Ketuk layanan di dashboard untuk melihat harga, estimasi, jam operasional, dan alamat mitra.
5. Pilih **Buka di Google Maps**. Android membuka Google Maps atau browser melalui tautan HTTPS. Mode demo memakai alamat mitra.

## Integrasi REST Katalog

Saat endpoint backend tersedia, jalankan aplikasi dengan URL lengkap endpoint katalog:

```sh
flutter run --dart-define=LUVO_CATALOG_URL=https://api.example.com/laundry
```

Endpoint katalog menerima `GET` dan mengembalikan HTTP 200 dengan array JSON. Gunakan satu objek untuk MVP dan array kosong jika katalog belum tersedia. Contoh respons dengan nilai lokasi ilustratif:

```json
[
  {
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

`latitude` dan `longitude` diisi sebagai pasangan koordinat mitra. Jika salah satunya kosong, peta memakai nama dan alamat. Field opsional `rating` dan `jarak_km` menerima angka. Konfigurasi URL yang gagal akan menampilkan aksi **Coba lagi** di aplikasi.

## Struktur Katalog

| Lokasi | Tanggung jawab |
| --- | --- |
| `lib/models/laundry.dart` | Model laundry, layanan, dan pemetaan JSON |
| `lib/data/katalog_laundry_repository.dart` | Sumber data demo dan REST |
| `lib/pages/dashboard_page.dart` | Daftar layanan, pencarian, dan navigasi pelanggan |
| `lib/pages/katalog_laundry_page.dart` | Halaman daftar mitra yang memakai repository yang sama |
| `lib/pages/detail_laundry_page.dart` | Profil mitra, daftar layanan, dan tombol Google Maps |
| `android/app/src/main/kotlin/com/example/luvo/MainActivity.kt` | Membuka lokasi di Google Maps melalui Android |

## Project Status

Currently in planning and development.

## License

Not specified.
