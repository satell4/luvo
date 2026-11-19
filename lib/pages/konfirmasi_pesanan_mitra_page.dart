import 'package:flutter/material.dart';

import '../data/dummy_pesanan.dart';
import '../models/pesanan.dart';
import '../models/notifikasi.dart';
import '../services/notifikasi_service.dart';
import '../services/pesanan_service.dart';
import '../theme/app_colors.dart';
import '../utils/format_rupiah.dart';
import '../utils/format_tanggal.dart';
import '../widgets/kartu_bagian.dart';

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

  final alasanController = TextEditingController();

  Pesanan get pesanan => widget.pesanan;

  @override
  void dispose() {
    alasanController.dispose();
    super.dispose();
  }

  int hitungTotal() {
    final int biayaLayanan = (pesanan.layanan.hargaPerKg * pesanan.beratKg)
        .round();
    final int biayaAntarJemput = (tarifAntarJemputPerKm * pesanan.jarakKm)
        .round();
    return biayaLayanan + biayaAntarJemput;
  }

  Color warnaStatus() {
    if (pesanan.status == StatusPesanan.diterima) {
      return AppColors.accent;
    }
    if (pesanan.status == StatusPesanan.ditolak) {
      return AppColors.merah;
    }
    return AppColors.teksAbu;
  }

  void tampilkanPesan(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> simpanStatus(StatusPesanan statusBaru, String alasan) async {
    if (pesanan.id == null) {
      tampilkanPesan('Pesanan tidak punya nomor, tidak bisa diproses');
      return;
    }

    setState(() {
      sedangMenyimpan = true;
    });

    try {
      final Pesanan hasil = await PesananService.ubahStatus(
        pesanan.id!,
        statusBaru,
        alasan,
      );
      if (!mounted) return;
      setState(() {
        pesanan.status = hasil.status;
        pesanan.alasanTolak = hasil.alasanTolak;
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
      } else {
        tampilkanPesan('Pesanan ${teksStatus(hasil.status).toLowerCase()}');
      }
    } catch (galat) {
      if (!mounted) return;
      tampilkanPesan('Gagal menyimpan: ${PesananService.pesanGagal(galat)}');
    } finally {
      if (mounted) {
        setState(() {
          sedangMenyimpan = false;
        });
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
              onPressed: () {
                Navigator.pop(context);
              },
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

  void tolakPesanan() {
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
              onPressed: () {
                Navigator.pop(context);
              },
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

  @override
  Widget build(BuildContext context) {
    final bool sudahDiproses =
        pesanan.status != StatusPesanan.menungguKonfirmasi || sedangMenyimpan;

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
                  child: const Text('Terima'),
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
            judul: 'Total Estimasi',
            ikon: Icons.payments,
            isi: Text(
              formatRupiah(hitungTotal()),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
