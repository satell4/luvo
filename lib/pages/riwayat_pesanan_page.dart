import 'package:flutter/material.dart';
import '../controllers/pesanan_controller.dart';
import '../models/pesanan.dart';
import '../theme/app_colors.dart';
import '../theme/app_fonts.dart';
import '../utils/cetak_struk_pdf.dart';
import '../utils/format_rupiah.dart';
import '../utils/format_tanggal.dart';

class RiwayatPesananPage extends StatefulWidget {
  const RiwayatPesananPage({super.key});

  @override
  State<RiwayatPesananPage> createState() => _RiwayatPesananPageState();
}

class _RiwayatPesananPageState extends State<RiwayatPesananPage> {
  String filter = 'Semua';
  int? _printingId;

  final controller = PesananController.instance;

  @override
  void initState() {
    super.initState();
    controller.muatDaftarPesanan();
  }

  bool _sesuaiFilter(Pesanan pesanan) {
    switch (filter) {
      case 'Diproses':
        return ![
          StatusPesanan.selesai,
          StatusPesanan.ditolak,
          StatusPesanan.dibatalkan,
        ].contains(pesanan.status);
      case 'Selesai':
        return pesanan.status == StatusPesanan.selesai;
      default:
        return true;
    }
  }

  Color _warnaStatus(StatusPesanan status) {
    switch (status) {
      case StatusPesanan.selesai:
        return AppColors.accent;
      case StatusPesanan.ditolak:
      case StatusPesanan.dibatalkan:
        return AppColors.merah;
      default:
        return AppColors.primary;
    }
  }

  String _formatBerat(double berat) {
    return berat % 1 == 0
        ? berat.toStringAsFixed(0)
        : berat.toStringAsFixed(1);
  }

  String _formatEstimasi(String tanggal) {
    final hasil = DateTime.tryParse(tanggal);

    if (hasil == null) return tanggal;

    return formatTanggal(hasil);
  }

  Future<void> _cetakStruk(Pesanan pesanan, int index) async {
    if (_printingId != null) return;

    setState(() => _printingId = index);

    try {
      await cetakStrukPesananPdf(pesanan);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mencetak struk PDF: $e'),
          backgroundColor: AppColors.merah,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _printingId = null);
      }
    }
  }

  Widget _kartuPesanan(Pesanan pesanan, int index) {
    final warna = _warnaStatus(pesanan.status);
    final sedangMencetak = _printingId == index;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.putih,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.local_laundry_service_rounded,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pesanan #${pesanan.id ?? '-'}',
                      style: AppFonts.heading(size: 15),
                    ),
                    Text(
                      formatTanggal(pesanan.tanggalJemput),
                      style: AppFonts.body(
                        size: 12,
                        color: AppColors.teksAbu,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: warna.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  teksStatus(pesanan.status),
                  style: AppFonts.body(
                    size: 10,
                    weight: FontWeight.w700,
                    color: warna,
                  ),
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(
              height: 1,
              color: AppColors.border,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${pesanan.layanan.nama} · ${_formatBerat(pesanan.beratKg)} kg',
                  style: AppFonts.body(
                    size: 13,
                    color: AppColors.teksAbu,
                  ),
                ),
              ),
              Text(
                formatRupiah(pesanan.totalHarga),
                style: AppFonts.heading(
                  size: 15,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Jadwal Jemput: ${pesanan.jamJemput}',
            style: AppFonts.body(
              size: 12,
              color: AppColors.teksAbu,
            ),
          ),
          if (pesanan.estimasiSelesai.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.event_available_rounded,
                  size: 16,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Estimasi Selesai: ${_formatEstimasi(pesanan.estimasiSelesai)}',
                    style: AppFonts.body(
                      size: 12,
                      weight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (pesanan.tambahanEstimasiHari > 0) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.kuning.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Penyesuaian overload: estimasi penyelesaian bertambah ${pesanan.tambahanEstimasiHari} hari sesuai persetujuanmu.',
                style: AppFonts.body(
                  size: 11,
                  color: AppColors.teks,
                  weight: FontWeight.w600,
                ),
              ),
            ),
          ],
          if (pesanan.status == StatusPesanan.ditolak &&
              pesanan.alasanTolak.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Alasan: ${pesanan.alasanTolak}',
              style: AppFonts.body(
                size: 12,
                color: AppColors.merah,
              ),
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: sedangMencetak
                  ? null
                  : () => _cetakStruk(pesanan, index),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(
                  color: AppColors.primary,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: sedangMencetak
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(
                      Icons.picture_as_pdf_rounded,
                      size: 18,
                    ),
              label: Text(
                sedangMencetak
                    ? 'Menyiapkan Struk...'
                    : 'Cetak Struk PDF',
                style: AppFonts.body(
                  size: 13,
                  weight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kontenRiwayat() {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final daftar = controller.daftarPesanan
            .where(_sesuaiFilter)
            .toList();

        if (controller.sedangMemuat &&
            controller.daftarPesanan.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (controller.pesanError != null &&
            controller.daftarPesanan.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.cloud_off_rounded,
                  size: 45,
                  color: AppColors.teksAbu,
                ),
                const SizedBox(height: 12),
                Text(
                  controller.pesanError!,
                  textAlign: TextAlign.center,
                  style: AppFonts.body(
                    color: AppColors.teksAbu,
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: controller.muatDaftarPesanan,
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: controller.muatDaftarPesanan,
          child: daftar.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    const SizedBox(height: 120),
                    const Icon(
                      Icons.receipt_long_rounded,
                      size: 55,
                      color: AppColors.teksAbu,
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: Text(
                        'Belum ada riwayat pesanan.',
                        style: AppFonts.body(
                          color: AppColors.teksAbu,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        'Tarik ke bawah untuk memuat ulang.',
                        style: AppFonts.body(
                          size: 12,
                          color: AppColors.teksAbu,
                        ),
                      ),
                    ),
                  ],
                )
              : ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: daftar.length,
                  itemBuilder: (context, index) {
                    return _kartuPesanan(
                      daftar[index],
                      index,
                    );
                  },
                ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Pesanan'),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              children: ['Semua', 'Diproses', 'Selesai'].map((item) {
                final aktif = filter == item;

                return ChoiceChip(
                  label: Text(item),
                  selected: aktif,
                  showCheckmark: false,
                  labelStyle: AppFonts.body(
                    size: 13,
                    weight: FontWeight.w600,
                    color: aktif
                        ? AppColors.putih
                        : AppColors.teksAbu,
                  ),
                  onSelected: (_) {
                    setState(() => filter = item);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _kontenRiwayat(),
            ),
          ],
        ),
      ),
    );
  }
}
