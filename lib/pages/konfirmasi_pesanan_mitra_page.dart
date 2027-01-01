import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../data/dummy_pesanan.dart';
import '../models/pesanan.dart';
import '../models/notifikasi.dart';
import '../services/notifikasi_service.dart';
import '../services/pesanan_service.dart';
import '../controllers/pesanan_controller.dart';
import '../theme/app_colors.dart';
import '../utils/format_rupiah.dart';
import '../utils/format_tanggal.dart';
import '../widgets/kartu_bagian.dart';
import 'camera_page.dart';

class KonfirmasiPesananMitraPage extends StatefulWidget {
  final Pesanan pesanan;

  const KonfirmasiPesananMitraPage({super.key, required this.pesanan});

  @override
  State<KonfirmasiPesananMitraPage> createState() =>
      _KonfirmasiPesananMitraPageState();
}

class _KonfirmasiPesananMitraPageState
    extends State<KonfirmasiPesananMitraPage> {
  bool sedangMenyimpan = false;
  bool _sedangUploadFoto = false;

  final alasanController = TextEditingController();
  final beratAkhirController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  String? _pathFotoDokumentasi;
  bool _isPrinting = false;

  Pesanan get pesanan => widget.pesanan;

  @override
  void dispose() {
    alasanController.dispose();
    beratAkhirController.dispose();
    super.dispose();
  }

  int hitungBiayaLayanan() {
    return (pesanan.layanan.hargaPerKg * pesanan.beratDipakai).round();
  }

  int hitungBiayaAntarJemput() {
    return (tarifAntarJemputPerKm * pesanan.jarakKm).round();
  }

  int hitungTotal() {
    return hitungBiayaLayanan() + hitungBiayaAntarJemput();
  }

  Color warnaStatus() {
    switch (pesanan.status) {
      case StatusPesanan.diterima:
        return AppColors.accent;
      case StatusPesanan.ditolak:
      case StatusPesanan.dibatalkan:
        return AppColors.merah;
      default:
        return AppColors.teksAbu;
    }
  }

  void tampilkanPesan(String teks, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(teks),
        backgroundColor: isError ? AppColors.merah : null,
      ),
    );
  }

  Future<void> _unggahFotoKeServer(String localPath) async {
    if (pesanan.id == null) {
      setState(() => _pathFotoDokumentasi = localPath);
      tampilkanPesan(
        'Foto tersimpan lokal (ID pesanan tidak tersedia untuk upload server)',
        isError: true,
      );
      return;
    }

    setState(() {
      _pathFotoDokumentasi = localPath;
      _sedangUploadFoto = true;
    });

    try {
      final pesananTerbaru = await PesananService.unggahFotoDokumentasi(
        pesanan.id!,
        localPath,
      );

      if (!mounted) return;

      setState(() {
        pesanan.fotoDokumentasiUrl = pesananTerbaru.fotoDokumentasiUrl;
      });

      tampilkanPesan('Foto dokumentasi berhasil diunggah ke server!');
    } catch (e) {
      if (!mounted) return;
      tampilkanPesan(
        'Gagal mengunggah foto ke server: ${PesananService.pesanGagal(e)}',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _sedangUploadFoto = false);
      }
    }
  }

  Future<void> _bukaKameraDokumentasi() async {
    try {
      final hasilPath = await Navigator.push<String>(
        context,
        MaterialPageRoute(builder: (context) => const CameraPage()),
      );

      if (hasilPath != null && mounted) {
        await _unggahFotoKeServer(hasilPath);
      }
    } catch (e) {
      tampilkanPesan('Gagal membuka kamera: $e', isError: true);
    }
  }

  Future<void> _pilihDariGaleri() async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (picked == null) return;

      final directory = await getApplicationDocumentsDirectory();
      final folderDokumentasi = Directory(
        '${directory.path}/dokumentasi_cucian',
      );

      if (!await folderDokumentasi.exists()) {
        await folderDokumentasi.create(recursive: true);
      }

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final targetPath = '${folderDokumentasi.path}/galeri_$timestamp.jpg';

      final savedFile = await File(picked.path).copy(targetPath);

      if (!mounted) return;

      await _unggahFotoKeServer(savedFile.path);
    } on PlatformException catch (e) {
      tampilkanPesan('Izin akses galeri ditolak (${e.code}).', isError: true);
    } catch (e) {
      tampilkanPesan('Gagal memproses foto dari galeri: $e', isError: true);
    }
  }

  Future<void> _cetakStrukPdf() async {
    if (_isPrinting) return;

    setState(() => _isPrinting = true);

    try {
      final pdf = pw.Document();

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.roll80,
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Center(
                  child: pw.Text(
                    'LUVO LAUNDRY',
                    style: pw.TextStyle(
                      fontSize: 15,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.Center(
                  child: pw.Text(
                    'Struk Bukti Transaksi Pesanan',
                    style: const pw.TextStyle(fontSize: 9),
                  ),
                ),
                pw.Divider(),
                pw.Text(
                  'Status    : ${teksStatus(pesanan.status)}',
                  style: const pw.TextStyle(fontSize: 9),
                ),
                pw.Text(
                  'Pelanggan : ${pesanan.namaPelanggan}',
                  style: const pw.TextStyle(fontSize: 9),
                ),
                pw.Text(
                  'Alamat    : ${pesanan.alamat}',
                  style: const pw.TextStyle(fontSize: 9),
                ),
                pw.Text(
                  'Jarak     : ${pesanan.jarakKm} km',
                  style: const pw.TextStyle(fontSize: 9),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  'Layanan   : ${pesanan.layanan.nama}',
                  style: const pw.TextStyle(fontSize: 9),
                ),
                pw.Text(
                  'Berat     : ${pesanan.beratDipakai} kg',
                  style: const pw.TextStyle(fontSize: 9),
                ),
                pw.Text(
                  'Jemput    : ${formatTanggal(pesanan.tanggalJemput)}, ${pesanan.jamJemput}',
                  style: const pw.TextStyle(fontSize: 9),
                ),
                pw.Text(
                  'Antar     : Pukul ${formatJam(pesanan.jamAntar)}',
                  style: const pw.TextStyle(fontSize: 9),
                ),
                if (pesanan.catatan.isNotEmpty)
                  pw.Text(
                    'Catatan   : ${pesanan.catatan}',
                    style: const pw.TextStyle(fontSize: 9),
                  ),
                pw.Divider(),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'Biaya Layanan',
                      style: const pw.TextStyle(fontSize: 9),
                    ),
                    pw.Text(
                      formatRupiah(hitungBiayaLayanan()),
                      style: const pw.TextStyle(fontSize: 9),
                    ),
                  ],
                ),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'Antar-Jemput',
                      style: const pw.TextStyle(fontSize: 9),
                    ),
                    pw.Text(
                      formatRupiah(hitungBiayaAntarJemput()),
                      style: const pw.TextStyle(fontSize: 9),
                    ),
                  ],
                ),
                pw.Divider(),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'TOTAL ESTIMASI',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      formatRupiah(hitungTotal()),
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 10),
                pw.Center(
                  child: pw.Text(
                    'Terima kasih telah menggunakan Luvo!',
                    style: const pw.TextStyle(fontSize: 8),
                  ),
                ),
              ],
            );
          },
        ),
      );

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name: 'Struk_Luvo_${pesanan.namaPelanggan.replaceAll(' ', '_')}.pdf',
      );
    } catch (e) {
      tampilkanPesan(
        'Gagal mencetak atau mengekspor struk PDF: $e',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isPrinting = false);
      }
    }
  }

  Future<void> simpanStatus(StatusPesanan statusBaru, String alasan) async {
    if (pesanan.id == null) {
      tampilkanPesan(
        'Pesanan tidak punya nomor, tidak bisa diproses',
        isError: true,
      );
      return;
    }

    if (pesanan.status != StatusPesanan.menungguKonfirmasi) {
      tampilkanPesan('Pesanan sudah diproses sebelumnya', isError: true);
      return;
    }

    setState(() => sedangMenyimpan = true);

    try {
      final berhasil = await PesananController.instance.ubahStatus(
        pesanan.id!,
        statusBaru,
        alasanTolak: alasan,
        keterangan: statusBaru == StatusPesanan.diterima
            ? 'Pesanan diterima oleh mitra'
            : 'Pesanan ditolak oleh mitra',
      );

      if (!mounted) return;

      if (!berhasil) {
        tampilkanPesan(
          PesananController.instance.pesanError ??
              'Gagal menyimpan status pesanan',
          isError: true,
        );
        return;
      }

      final pesananTerbaru = PesananController.instance.pesananAktif;

      setState(() {
        if (pesananTerbaru != null) {
          pesanan.status = pesananTerbaru.status;
          pesanan.alasanTolak = pesananTerbaru.alasanTolak;
        } else {
          pesanan.status = statusBaru;
          pesanan.alasanTolak = alasan;
        }
      });

      if (statusBaru == StatusPesanan.diterima) {
        NotifikasiService.instance.tambahNotifikasi(
          judul: 'Pesanan #${pesanan.id} Dikonfirmasi Mitra',
          pesan:
              'Pesanan dari ${pesanan.namaPelanggan} (${pesanan.layanan.nama}) telah diterima dan siap diproses.',
          tipe: TipeNotifikasi.konfirmasi,
          pesananId: pesanan.id,
          context: context,
        );
      } else if (statusBaru == StatusPesanan.ditolak) {
        NotifikasiService.instance.tambahNotifikasi(
          judul: 'Pesanan #${pesanan.id} Ditolak',
          pesan:
              'Pesanan dari ${pesanan.namaPelanggan} ditolak: ${alasan.isNotEmpty ? alasan : "Kapasitas tidak mencukupi"}.',
          tipe: TipeNotifikasi.ditolak,
          pesananId: pesanan.id,
          context: context,
        );
      }

      tampilkanPesan('Status pesanan berhasil diperbarui');
    } catch (galat) {
      if (!mounted) return;

      tampilkanPesan('Gagal menyimpan status: $galat', isError: true);
    } finally {
      if (mounted) {
        setState(() => sedangMenyimpan = false);
      }
    }
  }

  void terimaPesanan() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Terima Pesanan?'),
          content: Text(
            'Pesanan dari ${pesanan.namaPelanggan} akan diterima. Harga akhir dikonfirmasi setelah cucian ditimbang.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                simpanStatus(StatusPesanan.diterima, '');
              },
              child: const Text('Terima'),
            ),
          ],
        );
      },
    );
  }

  Future<void> simpanBeratAkhir(double beratAkhir) async {
    if (pesanan.id == null) return;

    setState(() => sedangMenyimpan = true);

    final berhasil = await PesananController.instance.simpanBeratAkhir(
      pesanan.id!,
      beratAkhir,
    );

    if (!mounted) return;

    setState(() => sedangMenyimpan = false);

    if (!berhasil) {
      tampilkanPesan(
        PesananController.instance.pesanError ?? 'Gagal menyimpan berat akhir',
        isError: true,
      );
      return;
    }

    final pesananTerbaru = PesananController.instance.pesananAktif;

    setState(() {
      if (pesananTerbaru != null) {
        pesanan.beratAkhirKg = pesananTerbaru.beratAkhirKg;
        pesanan.biayaLayanan = pesananTerbaru.biayaLayanan;
        pesanan.totalHarga = pesananTerbaru.totalHarga;
      } else {
        pesanan.beratAkhirKg = beratAkhir;
      }
    });

    NotifikasiService.instance.tambahNotifikasi(
      judul: 'Harga Akhir Pesanan #${pesanan.id}',
      pesan:
          'Cucian sudah ditimbang ${pesanan.beratDipakai} kg. Harga akhir ${formatRupiah(hitungTotal())}.',
      tipe: TipeNotifikasi.konfirmasi,
      pesananId: pesanan.id,
      context: context,
    );

    tampilkanPesan('Harga akhir berhasil dikonfirmasi');
  }

  void isiBeratAkhir() {
    beratAkhirController.text = pesanan.beratDipakai.toString();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Berat Hasil Timbang'),
          content: TextField(
            controller: beratAkhirController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Berat akhir (kg)',
              helperText: 'Perkiraan pelanggan: ${pesanan.beratKg} kg',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                final teks = beratAkhirController.text.replaceAll(',', '.');
                final berat = double.tryParse(teks) ?? 0;

                if (berat <= 0 || berat > 100) {
                  tampilkanPesan(
                    'Berat harus lebih dari 0 dan maksimal 100 kg',
                    isError: true,
                  );
                  return;
                }

                Navigator.pop(context);
                simpanBeratAkhir(berat);
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  void tolakPesanan() {
    alasanController.clear();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Tolak Pesanan?'),
          content: TextField(
            controller: alasanController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Alasan penolakan',
              hintText: 'Contoh: kapasitas penuh hari ini (opsional)',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                simpanStatus(
                  StatusPesanan.ditolak,
                  alasanController.text.trim(),
                );
              },
              child: const Text(
                'Tolak',
                style: TextStyle(color: AppColors.merah),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget barisInfo(String label, String isi) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(color: AppColors.teksAbu),
            ),
          ),
          Expanded(child: Text(isi)),
        ],
      ),
    );
  }

  Widget _buildPreviewDokumentasi() {
    final urlServer = PesananService.urlFotoDokumentasi(
      pesanan.fotoDokumentasiUrl,
    );

    if (urlServer.isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(
              urlServer,
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return const SizedBox(
                  height: 180,
                  child: Center(child: CircularProgressIndicator()),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                if (_pathFotoDokumentasi != null &&
                    File(_pathFotoDokumentasi!).existsSync()) {
                  return Image.file(
                    File(_pathFotoDokumentasi!),
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  );
                }
                return Container(
                  height: 140,
                  width: double.infinity,
                  color: Colors.grey.shade200,
                  alignment: Alignment.center,
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.broken_image, color: AppColors.teksAbu),
                      SizedBox(height: 6),
                      Text(
                        'Gagal memuat foto dokumentasi dari server',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.teksAbu,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tersimpan di server: ${pesanan.fotoDokumentasiUrl}',
            style: const TextStyle(fontSize: 11, color: AppColors.teksAbu),
          ),
        ],
      );
    }

    if (_pathFotoDokumentasi != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.file(
              File(_pathFotoDokumentasi!),
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tersimpan di lokal: $_pathFotoDokumentasi',
            style: const TextStyle(fontSize: 11, color: AppColors.teksAbu),
          ),
        ],
      );
    }

    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    final sudahDiproses =
        pesanan.status != StatusPesanan.menungguKonfirmasi || sedangMenyimpan;

    final sudahDiterima = pesanan.status == StatusPesanan.diterima;

    final bisaTimbang =
        pesanan.status == StatusPesanan.diterima ||
        pesanan.status == StatusPesanan.dijemput;

    final sudahDitimbang = pesanan.beratAkhirKg != null;

    final sudahAdaFoto =
        pesanan.fotoDokumentasiUrl.isNotEmpty || _pathFotoDokumentasi != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Pesanan Masuk')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: sudahDiproses ? null : tolakPesanan,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.merah,
                    side: const BorderSide(color: AppColors.merah),
                    minimumSize: const Size(0, 50),
                  ),
                  child: const Text('Tolak'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: sudahDiproses ? null : terimaPesanan,
                  child: sedangMenyimpan
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Terima'),
                ),
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          KartuBagian(
            judul: 'Status Pesanan',
            ikon: Icons.info,
            isi: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: warnaStatus(),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    teksStatus(pesanan.status),
                    style: const TextStyle(
                      color: AppColors.putih,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (pesanan.alasanTolak.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text('Alasan: ${pesanan.alasanTolak}'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          KartuBagian(
            judul: 'Pelanggan',
            ikon: Icons.person,
            isi: Column(
              children: [
                barisInfo('Nama', pesanan.namaPelanggan),
                barisInfo('Alamat', pesanan.alamat),
                barisInfo('Jarak', '${pesanan.jarakKm} km'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          KartuBagian(
            judul: 'Detail Pesanan',
            ikon: Icons.receipt_long,
            isi: Column(
              children: [
                barisInfo('Layanan', pesanan.layanan.nama),
                barisInfo('Berat', '${pesanan.beratKg} kg (perkiraan)'),
                if (sudahDitimbang)
                  barisInfo(
                    'Berat akhir',
                    '${pesanan.beratAkhirKg} kg (ditimbang)',
                  ),
                barisInfo(
                  'Catatan',
                  pesanan.catatan.isEmpty ? '-' : pesanan.catatan,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          KartuBagian(
            judul: 'Jadwal',
            ikon: Icons.calendar_month,
            isi: Column(
              children: [
                barisInfo(
                  'Jemput',
                  '${formatTanggal(pesanan.tanggalJemput)}, ${pesanan.jamJemput}',
                ),
                barisInfo('Antar', 'Pukul ${formatJam(pesanan.jamAntar)}'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          KartuBagian(
            judul: sudahDitimbang ? 'Harga Akhir' : 'Total Estimasi',
            ikon: Icons.payments,
            isi: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  formatRupiah(hitungTotal()),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  sudahDitimbang
                      ? 'Dihitung dari berat hasil timbang.'
                      : 'Masih perkiraan. Timbang cucian untuk menetapkan harga akhir.',
                  style: const TextStyle(
                    color: AppColors.teksAbu,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: bisaTimbang && !sedangMenyimpan
                      ? isiBeratAkhir
                      : null,
                  icon: const Icon(Icons.scale),
                  label: Text(
                    sudahDitimbang ? 'Ubah Berat Timbang' : 'Isi Berat Timbang',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          KartuBagian(
            judul: 'Dokumentasi Cucian',
            ikon: Icons.camera_alt,
            isi: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (sudahAdaFoto) ...[
                  _buildPreviewDokumentasi(),
                  const SizedBox(height: 12),
                ] else ...[
                  Text(
                    sudahDiterima
                        ? 'Ambil atau pilih foto kondisi cucian untuk diunggah ke server.'
                        : 'Terima pesanan terlebih dahulu untuk mengunggah dokumentasi cucian.',
                    style: const TextStyle(
                      color: AppColors.teksAbu,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (_sedangUploadFoto)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: LinearProgressIndicator(),
                  ),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: (sudahDiterima && !_sedangUploadFoto)
                            ? _bukaKameraDokumentasi
                            : null,
                        icon: const Icon(Icons.camera_alt),
                        label: Text(
                          !sudahAdaFoto ? 'Buka Kamera' : 'Foto Ulang',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: (sudahDiterima && !_sedangUploadFoto)
                            ? _pilihDariGaleri
                            : null,
                        icon: const Icon(Icons.photo_library),
                        label: const Text('Pilih Galeri'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          KartuBagian(
            judul: 'Struk Transaksi',
            ikon: Icons.print,
            isi: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  sudahDiterima
                      ? 'Cetak struk bukti pesanan via printer Bluetooth/sistem atau simpan sebagai PDF.'
                      : 'Terima pesanan terlebih dahulu untuk mencetak struk transaksi.',
                  style: const TextStyle(
                    color: AppColors.teksAbu,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: (_isPrinting || !sudahDiterima)
                      ? null
                      : _cetakStrukPdf,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    foregroundColor: AppColors.putih,
                    minimumSize: const Size(0, 48),
                  ),
                  icon: _isPrinting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.putih,
                          ),
                        )
                      : const Icon(Icons.picture_as_pdf),
                  label: Text(
                    _isPrinting
                        ? 'Menyiapkan Struk...'
                        : 'Cetak / Ekspor Struk PDF',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
