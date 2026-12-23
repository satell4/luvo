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

  const RingkasanPesananPage({
    super.key,
    required this.pesanan,
  });

  @override
  State<RingkasanPesananPage> createState() =>
      _RingkasanPesananPageState();
}

class _RingkasanPesananPageState extends State<RingkasanPesananPage> {
  final controller = PesananController.instance;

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

  String _formatTanggalApi(String tanggal) {
    final hasil = DateTime.tryParse(tanggal);

    if (hasil == null) return tanggal;

    return formatTanggal(hasil);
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

  Future<String?> _dialogPersetujuanOverload(
    InformasiOverload informasi,
  ) {
    final kapasitas = informasi.kapasitas;

    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: AppColors.kuning,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text('Penyesuaian Jadwal'),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(informasi.pesan),
                const SizedBox(height: 16),
                if (kapasitas != null) ...[
                  Text(
                    'Informasi Kapasitas',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _barisInfo(
                    'Kapasitas Harian',
                    kapasitas.kapasitasHarianKg == null
                        ? 'Tidak dibatasi'
                        : '${kapasitas.kapasitasHarianKg} kg',
                  ),
                  _barisInfo(
                    'Sudah Terpakai',
                    '${kapasitas.terpakaiKg} kg',
                  ),
                  _barisInfo(
                    'Total Proyeksi',
                    '${kapasitas.proyeksiKg} kg',
                  ),
                  _barisInfo(
                    'Kelebihan',
                    '${kapasitas.kelebihanKg} kg',
                  ),
                ],
                const SizedBox(height: 18),
                const Text(
                  'Pilih penyesuaian yang kamu setujui:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: const Icon(
                      Icons.calendar_today_rounded,
                      color: AppColors.primary,
                    ),
                    title: const Text('Tambah Estimasi'),
                    subtitle: Text(
                      'Estimasi bertambah ${informasi.tambahanEstimasiHari} hari. Selesai ${_formatTanggalApi(informasi.estimasiSelesai)}.',
                    ),
                    onTap: () {
                      Navigator.pop(context, 'tambahEstimasi');
                    },
                  ),
                ),
                if (informasi.tanggalJemputAlternatif != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      leading: const Icon(
                        Icons.event_available_rounded,
                        color: AppColors.accent,
                      ),
                      title: const Text('Geser Jadwal'),
                      subtitle: Text(
                        'Penjemputan ${_formatTanggalApi(informasi.tanggalJemputAlternatif!)}. Estimasi selesai ${_formatTanggalApi(informasi.estimasiSelesaiAlternatif ?? '')}.',
                      ),
                      onTap: () {
                        Navigator.pop(context, 'geserJadwal');
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batalkan Pesanan'),
            ),
          ],
        );
      },
    );
  }

  Future<void> kirimPesanan() async {
    if (sedangMengirim) return;

    setState(() => sedangMengirim = true);

    try {
      var hasil = await controller.buatPesanan(
        widget.pesanan,
      );

      if (!mounted) return;

      if (hasil == null && controller.informasiOverload != null) {
        final informasi = controller.informasiOverload!;

        final pilihan = await _dialogPersetujuanOverload(
          informasi,
        );

        if (!mounted || pilihan == null) return;

        hasil = await controller.buatPesanan(
          widget.pesanan,
          setujuOverload: true,
          pilihanOverload: pilihan,
        );

        if (!mounted) return;

        if (hasil == null && controller.informasiOverload != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Kapasitas berubah. Silakan periksa kembali penyesuaian pesanan.',
              ),
            ),
          );
          return;
        }
      }

      if (hasil == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              controller.pesanError ?? 'Pesanan gagal dikirim',
            ),
          ),
        );
        return;
      }

      final informasiOverload = hasil.tambahanEstimasiHari > 0
          ? ' Estimasi penyelesaian bertambah ${hasil.tambahanEstimasiHari} hari.'
          : '';

      NotifikasiService.instance.tambahNotifikasi(
        judul: 'Pesanan #${hasil.id} Terkirim',
        pesan:
            'Pesanan ${hasil.layanan.nama} berhasil dikirim dan sedang menunggu konfirmasi mitra.$informasiOverload',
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
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Nomor pesanan #${hasil.id}\nStatus: ${teksStatus(hasil.status)}',
                textAlign: TextAlign.center,
              ),
              if (hasil.estimasiSelesai.isNotEmpty) ...[
                const SizedBox(height: 12),
                _barisInfo(
                  'Estimasi Selesai',
                  _formatTanggalApi(hasil.estimasiSelesai),
                ),
              ],
              if (hasil.tambahanEstimasiHari > 0) ...[
                const SizedBox(height: 8),
                Text(
                  'Estimasi ditambah ${hasil.tambahanEstimasiHari} hari sesuai persetujuanmu.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.kuning,
                    fontSize: 12,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              const Text(
                'Mitra laundry akan segera mengonfirmasi pesananmu.',
                textAlign: TextAlign.center,
              ),
            ],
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

  Widget _barisInfo(String label, String isi) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.teksAbu,
                fontSize: 12,
              ),
            ),
          ),
          Expanded(
            child: Text(
              isi,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget barisInfo(String label, String isi) {
    return _barisInfo(label, isi);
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
          child: SizedBox(
            width: double.infinity,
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
              style: TextStyle(
                color: AppColors.teksAbu,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
