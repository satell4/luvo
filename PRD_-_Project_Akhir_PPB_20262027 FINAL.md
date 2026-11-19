# PRD - Project Akhir PPB 2026/2027 

Project: Luvo: Aplikasi Pencarian dan Pemesanan Layanan Laundry Berbasis Mobile 

Mata Kuliah: Pemrograman Perangkat Bergerak 

Program Studi: S1 Rekayasa Perangkat Lunak 

Tahun Akademik: 2026/2027 

Jumlah Anggota: 5 orang 

Repository: <u>https://github.com/ridanXD/luvo</u> 

Status Project: Planning 

## Overview 

Purpose: Memberikan ringkasan tingkat tinggi tentang produk, tujuan, dan value proposition-nya. 

|Field|Details|
|---|---|
|Product Name|Luvo-Laundry Finder|
|Date|15October2026|
|Objective|Memudahkan pengguna dalam mengakses layanan laundry dari satu<br>mitra melalui satu aplikasi,mulai dari memilih jenis layanan,melakukan<br>pemesanan dengan sistem antar-jemput,hingga memantau status<br>pesanan secara jelas dan terpusat.|
||Memudahkan pengguna menemukan dan membandingkan beberapa|
|Value|laundry tanpa harus mencari informasi secara terpisah melalui peta,|
|Proposition|media sosial,atau chat.Luvo juga menyediakan alur pemesanan serta<br>pembaruan status pesanan dalam satu aplikasi.|
|Target|Mahasiswa,pekerja,dan masyarakat yang menggunakan jasa laundry;|
|Audience|pemilik atau pengelola laundry sebagai mitra layanan.|



PRD - Project Akhir PPB 2026/2027 

1 

## Problem Statement 

Purpose: Mendefinisikan masalah spesifik yang hendak diselesaikan, pihak yang terdampak, kondisi saat ini, dan urgensi penyelesaiannya. 

- Problem Description: Pengguna yang membutuhkan jasa laundry sering mencari penyedia layanan melalui beberapa sumber, seperti Google Maps, media sosial, rekomendasi teman, atau komunikasi langsung dengan tempat laundry. Informasi layanan, harga, jam operasional, lokasi, dan opsi antarjemput dapat tersebar serta memiliki format berbeda-beda. Pengguna perlu membuka atau menghubungi beberapa laundry satu per satu sebelum menentukan pilihan. Setelah memilih laundry, proses pemesanan dan pengecekan status sering kali dilakukan secara manual melalui chat atau datang langsung. 

- Evidence: Pernyataan tersebut adalah hipotesis awal yang perlu diuji. Tim akan melakukan observasi dan wawancara singkat kepada calon pengguna serta pemilik/pengelola laundry untuk mengetahui cara pencarian laundry yang digunakan saat ini, kesulitan membandingkan harga, kebiasaan pemesanan, kebutuhan antar-jemput, dan cara memperoleh informasi status pesanan. Temuan aktual akan ditambahkan setelah riset selesai. 

- Impact: Pengguna dapat menghabiskan waktu untuk mencari informasi, kesulitan membandingkan opsi secara setara, dan perlu menghubungi laundry secara terpisah. Mitra laundry berpotensi menerima pertanyaan berulang dan mencatat pesanan secara manual, sehingga ada risiko informasi pesanan tidak tersusun atau status terlambat diperbarui. 

- Problem Scope: Luvo berfokus pada penemuan dan perbandingan mitra laundry, pengajuan pesanan, pengelolaan pesanan oleh mitra, serta pelacakan status pesanan. Luvo tidak menjanjikan semua mitra menyediakan layanan antar-jemput; ketersediaan layanan ditampilkan berdasarkan informasi masing-masing mitra. 

## Users 

#### Customer Segment: 

PRD - Project Akhir PPB 2026/2027 

2 

1. Pelanggan: Mahasiswa, pekerja, dan masyarakat umum yang ingin menemukan layanan laundry berdasarkan lokasi, jenis layanan, dan harga, kemudian memesan serta melihat status pengerjaan. 

2. Mitra Laundry: Pemilik atau pengelola laundry yang ingin menampilkan informasi usaha, mengatur layanan dan harga, menerima atau menolak pesanan, serta memperbarui status pengerjaan. 

#### User Persona: 

- Persona 1 – "Dina, Mahasiswa": Memiliki jadwal kuliah yang padat dan membutuhkan laundry di sekitar kos. Ia ingin membandingkan harga dan jenis layanan dari beberapa tempat sebelum memilih, tanpa harus mengirim pesan satu per satu. Ia juga ingin mengetahui apakah pesanan sudah diterima, sedang dikerjakan, atau selesai. 

- Persona 2 – "Bima, Pekerja": Memerlukan laundry secara berkala dan lebih memilih tempat yang lokasinya mudah dijangkau serta memiliki layanan antarjemput jika tersedia. Ia membutuhkan informasi harga dan jam operasional yang jelas agar bisa menentukan pilihan. 

- Persona 3 – "Pak Rudi, Pemilik Laundry": Mengelola pesanan harian dan menjawab pertanyaan pelanggan melalui chat atau telepon. Ia membutuhkan cara sederhana untuk menampilkan layanan dan harga serta memperbarui status pesanan agar pelanggan memperoleh informasi yang konsisten. 

#### Market Validation **→** UX Research: 

- Wawancarai calon pengguna tentang cara mencari laundry, faktor pemilihan, informasi yang dibutuhkan, dan cara melakukan pemesanan saat ini. 

- Wawancarai beberapa pemilik/pengelola laundry tentang pengelolaan layanan, harga, penerimaan pesanan, status pengerjaan, dan kesediaan menggunakan aplikasi. 

- Catat temuan beserta tanggal dan jumlah responden; jangan menyatakan hipotesis sebagai fakta sebelum validasi dilakukan. 

- Gunakan hasil riset untuk memvalidasi problem statement, memfinalisasi prioritas fitur, serta memperbaiki alur dan desain aplikasi. 

PRD - Project Akhir PPB 2026/2027 

3 

## Painpoints 

### User Pain Points 

|Category|Pain Point|Description|Impact|
|---|---|---|---|
|Information|Informasi laundry<br>tersebar|Harga,jenis layanan,jam<br>buka,dan lokasi<br>diperoleh dari sumber<br>yang berbeda.|Pengguna<br>membutuhkan waktu<br>lebih lama untuk<br>memilih.|
|Comparison|Sulit<br>membandingkan<br>pilihan|Informasi layanan dari<br>tiap laundry tidak selalu<br>ditampilkan dengan<br>format yang seragam.|Pengguna kesulitan<br>menentukan pilihan<br>berdasarkan kebutuhan<br>dan anggaran.|
|||Pengguna perlu||
|Workflow|Pemesanan<br>melalui kanal<br>terpisah|menelepon,mengirim<br>chat,atau datang<br>langsung sesuai prosedur<br>laundry.|Proses pemesanan<br>terasa kurang praktis<br>dan tidak terpusat.|
|||Pengguna perlu bertanya||
|Timeliness|Status pesanan<br>sulit diketahui|langsung untuk<br>mengetahui<br>perkembangan<br>pengerjaan.|Ketidakpastian dan<br>komunikasi berulang.|
|Location|Sulit menilai jarak<br>layanan|Pengguna perlu<br>berpindah antara<br>informasi laundry dan<br>aplikasi peta.|Pilihan mungkin kurang<br>sesuai dengan lokasi<br>pengguna.|



### Business Pain Points (Mitra Laundry) 

|Category|Pain Point|Description|Impact|
|---|---|---|---|
||Informasiusaha|Promosi dilakukan melalui|Calon pelanggan baru|
|Visibility|<br>tersebar|lokasi fisik,media sosial,<br>atau rekomendasi.|mungkin sulit<br>menemukan usaha.|
|Repetition|Pertanyaan|Pelanggan menanyakan|Waktu operasional|
||berulang|layanan,harga,lokasi,dan|tersita untuk menjawab<br>pertanyaan yang sama.|



PRD - Project Akhir PPB 2026/2027 

4 

|Category|Pain Point|Description|Impact|
|---|---|---|---|
|||jam operasional secara<br>berulang.||
|Workflow|Pencatatan<br>pesanan terpisah|Detail pesanan dapat<br>masuk melalui chat,<br>telepon,atau pencatatan<br>manual.|Risiko salah catat atau<br>kesulitan menelusuri<br>pesanan.|
|Timeliness|Pembaruan status<br>belum terpusat|Informasi perkembangan<br>pesanan disampaikan<br>secara manual.|Pelanggan harus<br>bertanya untuk<br>memperoleh<br>pembaruan.|



## Proposed Solution 

- Product Vision: Menjadi aplikasi yang memudahkan pelanggan memesan layanan laundry dari satu mitra, dengan layanan antar-jemput yang fleksibel, manajemen order yang tertata, dan status pesanan yang jelas. 

- Solution 1: Laundry Discovery & Comparison (Core Finder) 

   - Katalog layanan: Menampilkan daftar layanan milik mitra (cuci kiloan, cuci setrika, setrika saja, dry clean, dan lainnya) beserta harga, deskripsi singkat, dan estimasi waktu pengerjaan. 

   - Pemesanan layanan: Pelanggan memilih layanan terlebih dahulu, mengisi jumlah atau perkiraan berat cucian, dan menambahkan catatan khusus jika diperlukan. 

   - Skema antar-jemput: Pelanggan menentukan jam penjemputan dari slot waktu yang tersedia, serta memilih jadwal pengantaran kembali setelah cucian selesai. 

   - Manajemen order: Menampilkan status pesanan yang jelas (diterima, dijemput, dicuci, disetrika, siap diantar, selesai), disertai riwayat pesanan dan notifikasi perubahan status. 

   - Pengelolaan overload: Mitra dapat menetapkan batas kapasitas harian. Estimasi waktu selesai disesuaikan dengan beban antrean saat ini, dan slot penjemputan otomatis ditutup ketika kapasitas penuh. 

PRD - Project Akhir PPB 2026/2027 

5 

- Data pelanggan dan lokasi: Merchant dapat melihat data pelanggan beserta lokasi alamatnya, dengan tombol untuk membuka lokasi tersebut langsung melalui Google Maps agar memudahkan kurir. 

#### Solution 2: Order Management (Core Booking) 

- Form pemesanan: Memasukkan jumlah atau perkiraan berat cucian, catatan khusus, serta memilih jadwal penjemputan dan pengantaran. 

- Perhitungan harga otomatis: Sistem menghitung harga secara otomatis berdasarkan berat cucian (kg) dan jarak penjemputan/pengantaran dari lokasi pelanggan. Rincian harga (biaya layanan dan biaya antar-jemput) ditampilkan sebelum pesanan dikirim. 

- Pengaturan jam antar default: Pelanggan dapat menyimpan preferensi jam pengantaran di profil (misalnya pukul 16.00), sehingga otomatis terisi pada setiap pesanan baru dan tetap dapat diubah per pesanan. 

- Penanganan overload otomatis: Jika kapasitas harian terlampaui, sistem otomatis menambah hari pada estimasi penyelesaian atau menggeser jadwal ke hari berikutnya, tanpa perlu diatur manual oleh mitra dengan persetujuan pengguna. 

- Konfirmasi mitra: Mitra menerima atau menolak pesanan. Harga akhir dapat dikonfirmasi ulang setelah cucian ditimbang jika berat aktual berbeda dari perkiraan. 

- Status pesanan: Pesanan menampilkan status yang konsisten, misalnya Menunggu Konfirmasi, Diterima, Dijemput, Sedang Dikerjakan, Siap Diantar, Selesai, atau Ditolak/Dibatalkan sesuai kondisi. 

- Riwayat: Pelanggan dapat melihat pesanan yang aktif maupun sebelumnya. 

#### Solution 3: Service Communication & Trust 

- Notifikasi: Memberi tahu pelanggan tentang konfirmasi atau perubahan status pesanan. 

- Foto dokumentasi: Pelanggan atau mitra dapat mengambil/memilih foto yang relevan untuk dokumentasi pesanan apabila dibutuhkan. 

PRD - Project Akhir PPB 2026/2027 

6 

Rating dan ulasan: Fitur tambahan untuk membantu pengguna menilai pengalaman layanan, jika waktu pengembangan mencukupi. 

Scope Note: Luvo bukan layanan laundry milik satu toko, melainkan platform yang menampilkan banyak mitra namun untuk tugas ini dibikin satu merchant karena terlalu kompleks, untuk kedepannya akan dikembangkan agar dibuat banyak toko. Ketersediaan layanan antar-jemput, tarif, dan estimasi waktu bergantung pada data serta kebijakan masing-masing mitra. Pada MVP, pembayaran online tidak menjadi fokus; metode pembayaran awal dikonfirmasi saat pemesanan atau saat serah-terima sesuai kesepakatan mitra. 

## Feature List & Prioritization 

Purpose: Merinci fitur dan fungsionalitas produk beserta prioritas dan ketergantungannya. 

|Feature|Description|Priority|Dependencies|
|---|---|---|---|
|Login&Register|Pelanggan dan mitra<br>membuat akun serta<br>masuk sesuai peran.|Must-Have|Authentication,database,<br>validasi input|
|Role-based<br>Access|Membatasi akses fitur<br>pelanggan dan mitra<br>sesuai peran.|Must-Have|Authentication,aturan<br>akses backend|
|Katalog Layanan|Menampilkan layanan<br>yang dimiliki laundry|Must-Have|Database server,API|
|Detail Laundry|Menampilkan profil,<br>layanan,harga,jam<br>operasional,dan lokasi.|Must-Have|Database,API,file storage<br>untuk foto|
||Menampilkan lokasi|||
|Laundry Map|mitra yang tersimpan di<br>database pada Google<br>Maps.|Must-Have|Google Maps,koordinat<br>tersimpan|
||Pelanggan memilih|||
|Buat Pesanan|layanan,memasukkan<br>detail dan catatan,lalu<br>mengirim pesanan.|Must-Have|Login,API,database,<br>validasi|



PRD - Project Akhir PPB 2026/2027 

7 

|Feature|Description|Priority|Dependencies|
|---|---|---|---|
||Mitra menerima atau<br>menolak pesanan,|||
|Konfirmasi<br>Pesanan Mitra|memberikan keterangan<br>bila diperlukan,serta<br>mencetak struk<br>pesanan.|Must-Have|Role-based access,<br>database|
|Status Pesanan|Mitra memperbarui<br>status dan pelanggan<br>melihat status terkini.|Must-Have|Database server,API,state<br>management|
|Riwayat<br>Pesanan|Menampilkan pesanan<br>milik pelanggan dan<br>mitra sesuai hak akses.|Must-Have|Database dan autentikasi|
||Mitra dapat<br>menghasilkan dan||Role-based access,data|
|Cetak Struk<br>Pesanan|mencetak struk<br>transaksi/bukti pesanan<br>pelanggan(via printer<br>thermal Bluetooth atau<br>ekspor PDF).|Must-Have|pesanan&rincian harga<br>(database/API),izin<br>Bluetooth/perangkat,<br>package printer/PDF|
|REST API<br>Integration|Aplikasi bertukar data<br>dengan backend melalui<br>API.|Must-Have|Backend dan pengelolaan<br>error|
||Mengambil foto|||
|Camera Input|dokumentasi cucian<br>atau kondisi barang jika<br>relevan dengan<br>pesanan.|Must-Have|Izin kamera,package<br>kamera|
||Memilih dan menyimpan|||
|File Storage|foto profil,foto laundry,<br>atau dokumentasi<br>pesanan.|Must-Have|File picker/image picker,<br>penyimpanan file server|
||Mengelola data layanan,|||
|State<br>Management|formulir,status loading,<br>error,dan pesanan pada<br>UI.|Must-Have|Pola state management<br>yang dipilih tim|



PRD - Project Akhir PPB 2026/2027 

8 

|Feature|Description|Priority|Dependencies|
|---|---|---|---|
|Error Handling|Menangani input tidak<br>valid,data kosong,<br>koneksi gagal,API<br>gagal,unggah file<br>gagal,serta gagal<br>koneksi/cetak printer.|Must-Have|Validasi dan penanganan<br>exception|
|Notification|Memberi informasi<br>perubahan status atau<br>konfirmasi pesanan.|Must-Have|Layanan notifikasi dan<br>token perangkat|
||Pelanggan memberi||Database,aturan satu|
|Rating&Review|rating dan ulasan<br>setelah pesanan selesai.|Should-Have|ulasan per pesanan jika<br>diterapkan|
|Promo/<br>Voucher|Menampilkan promo<br>yang dikelola mitra atau<br>admin.|Could-Have|Model data promo dan<br>aturan validasi|
|Online Payment|Pembayaran digital di<br>dalam aplikasi.|Won't-Have<br>(MVP)|Payment gateway,verifikasi<br>transaksi,penanganan<br>refund|



#### Acceptance Criteria Utama: 

1. Pengguna dapat melihat katalog layanan milik mitra beserta harga dan estimasi waktu pengerjaan, dan data tersebut diambil dari server. 

2. Pengguna dapat membuat pesanan dengan memilih layanan, memasukkan berat cucian, serta menentukan jadwal penjemputan dan pengantaran. Pesanan tersimpan pada database dan hanya dapat diakses pihak berwenang. 

3. Sistem menghitung harga secara otomatis berdasarkan berat cucian (kg) dan jarak penjemputan/pengantaran, dan rincian harganya ditampilkan sebelum pesanan dikirim. 

4. Pengguna dapat menyimpan jam pengantaran default di profil, dan nilai tersebut terisi otomatis pada pesanan baru. 

5. Mitra dapat memproses pesanan, dan perubahan status tampil pada halaman pesanan pelanggan. 

PRD - Project Akhir PPB 2026/2027 

9 

6. Ketika kapasitas harian terlampaui, sistem otomatis menambah hari pada estimasi penyelesaian dan mengirim pesan notifikasi ke user, mitra dapat mengirim pesan ke WhatsApp secara manual dengan memberikan shortcut untuk langsung mengirim pesan ke WhatsApp user dengan diberikan template. 

7. Lokasi pelanggan yang tersimpan dapat ditampilkan kembali dan dibuka melalui Google Maps oleh admin atau kurir. 

8. Kamera dan pengelolaan file dapat digunakan pada alur dokumentasi yang ditentukan tim. 

9. Aplikasi memberi umpan balik saat loading, saat data kosong, dan saat terjadi kegagalan. 

10. Notifikasi perubahan pesanan diuji pada skenario yang didukung implementasi. 

## Technical Requirements 

Purpose: Menentukan teknologi, pengelolaan data, integrasi layanan, dan batasan teknis yang relevan untuk aplikasi. 

- Mobile Framework: Flutter dengan bahasa pemrograman Dart. Aplikasi ditargetkan berjalan pada Android sesuai kebutuhan project. 

- Architecture: Struktur kode dipisahkan berdasarkan tanggung jawab presentation, business/domain, dan data agar lebih mudah diuji dan dipelihara. Gunakan reusable components untuk elemen yang digunakan berulang. 

- State Management: Tim memilih satu pendekatan state management yang sesuai dengan pemahaman kelas dan menggunakannya secara konsisten. 

- Database: Menggunakan server-based database sebagai sumber data utama untuk pengguna, mitra laundry, layanan, pesanan, dan riwayat status. Local storage hanya menjadi pendukung jika diperlukan. 

- API Integration: REST API digunakan untuk autentikasi, membaca katalog, mengambil detail mitra, membuat pesanan, mengubah status, serta mengunggah atau mengambil informasi foto. Format request/response dan status error perlu didokumentasikan. 

PRD - Project Akhir PPB 2026/2027 

10 

- File Storage: Foto disimpan melalui mekanisme penyimpanan file yang dapat diakses sesuai hak pengguna. Data file atau URL disimpan bersama data terkait pada database. Jangan menaruh data sensitif di penyimpanan publik tanpa kontrol akses. 

- Camera: Aplikasi meminta izin kamera saat fitur dokumentasi digunakan dan menangani kondisi izin ditolak. 

- Google Maps/OpenstreenMap: Menampilkan lokasi laundry dari koordinat yang telah disimpan. API key harus dikonfigurasi secara benar dan tidak dicantumkan secara terbuka pada dokumentasi publik jika memerlukan pembatasan. 

- Notification: Mengirim pemberitahuan yang relevan, terutama ketika pesanan dikonfirmasi, ditolak, atau berubah status. Halaman status pesanan tetap menjadi sumber informasi utama jika notifikasi tidak diterima. 

- Error Handling: Menampilkan pesan yang dapat dipahami pengguna, menyediakan tindakan coba lagi saat sesuai, dan menghindari aplikasi berhenti akibat error yang dapat ditangani. 

- Security & Privacy: Menerapkan role access, validasi sisi server, pembatasan akses data pesanan, dan pengelolaan izin kamera/lokasi. Pengguna hanya boleh mengakses data yang diperlukan untuk perannya. 

- Technology Selection: Layanan backend, database, penyimpanan file, dan provider notifikasi akan dipilih dan dicatat oleh tim setelah pertimbangan ketersediaan, batas gratis, kemudahan integrasi, dan kemampuan untuk menjelaskan implementasinya. 

## Progress 

Purpose: Mencatat fitur yang telah diselesaikan, sedang dikerjakan, belum dimulai, kendala, dan rencana tindak lanjut. Perbarui bagian ini secara berkala berdasarkan keadaan sebenarnya. 

### Current Progress 

PRD - Project Akhir PPB 2026/2027 

11 

|Area|Status|Notes/Next Step|
|---|---|---|
|Ide dan nama<br>project|Selesai|Luvo–Laundry Finder|
|Judul project|Selesai|Ajukan dan pastikan tidak memiliki kesamaan inti<br>dengan project terdaftar di kelas.|
|PRD|Selesai|Tinjau bersama anggota tim;sesuaikan nama<br>anggota,scope,dan hasil riset.|
|Riset pengguna|Belum<br>dikerjakan|Rencanakan wawancara pelanggan dan mitra<br>laundry.|
|Project|Belum|Membuat flow project mau dibuat seperti apa dan|
|Architecturing|dikerjakan|membuat struktur project yang baik|
|Database dan API|Belum<br>dikerjakan|Pilih stack dan rancang skema pengguna,mitra,<br>layanan,pesanan,dan status.|
|Mobile app|Belum<br>dikerjakan|Implementasikan routing dan halaman inti.|
|Integrasi fitur wajib|Belum|Buat daftar uji terpisah untuk sembilan kategori|
|PPB|dikerjakan|fitur wajib.|
|Pengujian|Belum<br>dikerjakan|Uji skenario normal,data kosong,input tidak valid,<br>dan kegagalan koneksi.|
|Repository dan|Belum|Buat repository sesuai format penamaan pada|
|README|dikerjakan|pedoman dan lakukan commit bertahap.|



## Stakeholders and Approvals 

#### Stakeholders: 

|Stakeholder|Role|Responsibility|
|---|---|---|
|Dosen pengampu|Pembimbing/<br>Approver|Menelaah kelayakan PRD,memberi arahan,<br>dan menilai project.|
|Anggota tim|Product&Engineering<br>Team|Menyepakati kebutuhan,mengembangkan<br>aplikasi,menguji fitur,dan menjaga<br>dokumentasi.|
|Pelanggan/calon<br>pengguna|User Research<br>Participant|Memberi masukan terkait pencarian,<br>perbandingan,pemesanan,dan status<br>pesanan.|



PRD - Project Akhir PPB 2026/2027 

12 

|Stakeholder|Role|Responsibility|
|---|---|---|
|Mitra laundry|Service Partner/<br>Research Participant|Memberi masukan tentang layanan,harga,<br>operasional,dan pengelolaan pesanan.|



#### Approval Process: 

- PRD dibahas bersama anggota tim sebelum pengajuan. 

- Hipotesis problem divalidasi dengan observasi atau wawancara. 

- Perubahan scope, prioritas, dan alur dicatat pada PRD atau Feature Backlog. 

- Draft diajukan kepada dosen pengampu untuk memperoleh status validasi sesuai mekanisme kelas. 

- Persetujuan final dan tanggal milestone disesuaikan dengan jadwal resmi mata kuliah. 

## Appendix 

### References 

- Repository GitHub: https://github.com/ridanXD/luvo 

### Glossary 

- Luvo: Nama aplikasi pemesanan layanan laundry dengan antar-jemput. 

- Mitra Laundry: Penyedia jasa laundry yang menjadi mitra tunggal dalam aplikasi dan mengelola pesanan pelanggan. 

- Antar-Jemput: Layanan penjemputan cucian dari lokasi pelanggan dan pengantaran kembali setelah selesai diproses. 

- Slot Penjemputan: Rentang waktu penjemputan yang dapat dipilih pelanggan dan dibatasi oleh kapasitas harian. 

- Kapasitas Harian: Batas maksimal beban cucian (kg atau jumlah order) yang dapat dikerjakan mitra dalam satu hari. 

- Overload: Kondisi ketika jumlah cucian melebihi kapasitas harian sehingga estimasi penyelesaian bertambah. 

PRD - Project Akhir PPB 2026/2027 

13 

- Perhitungan Harga Otomatis: Penghitungan biaya berdasarkan berat cucian (kg) dan jarak penjemputan/pengantaran. 

- MVP (Minimum Viable Product): Versi awal produk yang berisi fitur inti untuk diuji. 

- REST API: Antarmuka pertukaran data antara aplikasi dan backend menggunakan HTTP. 

- Server-based Database: Database pada server yang digunakan sebagai sumber data utama. 

- State Management: Pendekatan untuk mengelola perubahan data dan state UI aplikasi. 

- File Storage: Mekanisme penyimpanan file seperti foto atau dokumentasi. 

- MoSCoW: Metode penentuan prioritas Must Have, Should Have, Could Have, dan Wonʼt Have. 

- Order Tracking: Tampilan status perkembangan pesanan pada aplikasi. 

### Attachments 

- Link repository GitHub: https://github.com/ridanXD/luvo 

- Catatan hasil wawancara: Menyusul. 

- Hasil pengujian fitur: Menyusul. 

PRD - Project Akhir PPB 2026/2027 

14 

