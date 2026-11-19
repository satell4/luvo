import 'package:flutter/material.dart';
import '../controllers/pesanan_controller.dart';
import '../data/dummy_pesanan.dart';
import '../models/pesanan.dart';
import '../models/notifikasi.dart';
import '../services/notifikasi_service.dart';
import '../theme/app_colors.dart';
import '../utils/format_rupiah.dart';
import '../utils/format_tanggal.dart';
import '../widgets/kartu_bagian.dart';

class RingkasanPesananPage extends StatefulWidget {
  final Pesanan pesanan;

  const RingkasanPesananPage({super.key, required this.pesanan});

  @override
  State<RingkasanPesananPage> createState() => _RingkasanPesananPageState();
}

class _RingkasanPesananPageState extends State<RingkasanPesananPage> {
  bool sedangMengirim = false;

  int hitungBiayaLayanan() {
    return (widget.pesanan.layanan.hargaPerKg *
            widget.pesanan.beratKg)
        .round();
  }

  int hitungBiayaAntarJemput() {
    return (tarifAntarJemputPerKm * widget.pesanan.jarakKm).round();
  }

  int hitungTotal() {
    return hitungBiayaLayanan() + hitungBiayaAntarJemput();
  }

  void konfirmasiKirim() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Kirim Pesanan?'),
          content: Text(
            'Total estimasi ${formatRupiah(hitungTotal())}. Pesanan akan dikirim ke mitra laundry.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                kirimPesanan();
              },
              child: const Text('Kirim'),
            ),
          ],
        );
      },
    );
  }

  Future<void> kirimPesanan() async {
    setState(() => sedangMengirim = true);

    try {
      final hasil = await PesananController.instance.buatPesanan(
        widget.pesanan,
      );

      if (!mounted) return;

      if (hasil == null) {
        final pesan = PesananController.instance.pesanError ??
            'Pesanan gagal dikirim';

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(pesan)),
        );
        return;
      }

      NotifikasiService.instance.tambahNotifikasi(
        judul: 'Pesanan #${hasil.id} Terkirim',
        pesan:
            'Pesanan ${widget.pesanan.layanan.nama} berhasil dikirim dan sedang menunggu konfirmasi mitra.',
        tipe: TipeNotifikasi.konfirmasi,
        pesananId: hasil.id,
      );

      tampilkanDialogSukses(hasil);
    } catch (galat) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengirim pesanan: $galat'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => sedangMengirim = false);
      }
    }
  }

  void tampilkanDialogSukses(Pesanan hasil) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          icon: const Icon(
            Icons.check_circle,
            color: AppColors.accent,
            size: 64,
          ),
          title: const Text('Pesanan Terkirim'),
          content: Text(
            'Nomor pesanan #${hasil.id}\nStatus: ${teksStatus(hasil.status)}\nMitra laundry akan segera mengonfirmasi pesananmu.',
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).popUntil(
                  (route) => route.isFirst,
                );
              },
              child: const Text('OK'),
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

  Widget barisHarga(String label, int harga, bool tebal) {
    final gaya = TextStyle(
      fontWeight: tebal ? FontWeight.bold : FontWeight.normal,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: gaya),
          Text(formatRupiah(harga), style: gaya),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pesanan = widget.pesanan;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ringkasan Pesanan'),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            onPressed: sedangMengirim ? null : konfirmasiKirim,
            child: sedangMengirim
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.primary,
                    ),
                  )
                : const Text('Kirim Pesanan'),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          KartuBagian(
            judul: 'Layanan',
            ikon: Icons.local_laundry_service,
            isi: Column(
              children: [
                barisInfo('Layanan', pesanan.layanan.nama),
                barisInfo('Berat', '${pesanan.beratKg} kg'),
                barisInfo(
                  'Catatan',
                  pesanan.catatan.isEmpty ? '-' : pesanan.catatan,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          KartuBagian(
            judul: 'Alamat & Jadwal',
            ikon: Icons.location_on,
            isi: Column(
              children: [
                barisInfo('Nama', pesanan.namaPelanggan),
                barisInfo('Alamat', pesanan.alamat),
                barisInfo(
                  'Jemput',
                  '${formatTanggal(pesanan.tanggalJemput)}, ${pesanan.jamJemput}',
                ),
                barisInfo(
                  'Antar',
                  'Pukul ${formatJam(pesanan.jamAntar)}',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          KartuBagian(
            judul: 'Rincian Harga',
            ikon: Icons.receipt_long,
            isi: Column(
              children: [
                barisHarga(
                  'Layanan (${pesanan.beratKg} kg x ${formatRupiah(pesanan.layanan.hargaPerKg)})',
                  hitungBiayaLayanan(),
                  false,
                ),
                barisHarga(
                  'Antar-jemput (${pesanan.jarakKm} km)',
                  hitungBiayaAntarJemput(),
                  false,
                ),
                const Divider(),
                barisHarga(
                  'Total Estimasi',
                  hitungTotal(),
                  true,
                ),
                const SizedBox(height: 4),
                const Text(
                  'Harga akhir dikonfirmasi setelah cucian ditimbang mitra.',
                  style: TextStyle(
                    color: AppColors.teksAbu,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const KartuBagian(
            judul: 'Pembayaran',
            ikon: Icons.payments,
            isi: Text(
              'Pembayaran dilakukan saat serah-terima cucian dengan mitra.',
              style: TextStyle(color: AppColors.teksAbu),
            ),
          ),
        ],
      ),
    );
  }
}
