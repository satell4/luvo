import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../controllers/pesanan_controller.dart';
import '../models/pesanan.dart';
import '../theme/app_colors.dart';
import '../theme/app_fonts.dart';

class PengaturanKapasitasPage extends StatefulWidget {
  const PengaturanKapasitasPage({super.key});

  @override
  State<PengaturanKapasitasPage> createState() =>
      _PengaturanKapasitasPageState();
}

class _PengaturanKapasitasPageState
    extends State<PengaturanKapasitasPage> {
  final controller = PesananController.instance;
  final kapasitasController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _muatKapasitas();
  }

  @override
  void dispose() {
    kapasitasController.dispose();
    super.dispose();
  }

  Future<void> _muatKapasitas() async {
    await controller.muatKapasitas();

    if (!mounted) return;

    final kapasitas = controller.kapasitas?.kapasitasHarianKg;

    if (kapasitas != null) {
      kapasitasController.text = kapasitas.toString();
    }
  }

  String _formatKg(double angka) {
    return angka % 1 == 0
        ? angka.toStringAsFixed(0)
        : angka.toStringAsFixed(1);
  }

  Future<void> _simpanKapasitas() async {
    FocusManager.instance.primaryFocus?.unfocus();

    final nilai = double.tryParse(
      kapasitasController.text.trim().replaceAll(',', '.'),
    );

    if (nilai == null || nilai < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan kapasitas yang valid'),
          backgroundColor: AppColors.merah,
        ),
      );
      return;
    }

    final berhasil = await controller.ubahKapasitas(nilai);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          berhasil
              ? 'Kapasitas harian berhasil diperbarui'
              : controller.pesanError ?? 'Gagal memperbarui kapasitas',
        ),
        backgroundColor:
            berhasil ? AppColors.accent : AppColors.merah,
      ),
    );
  }

  Widget _kartuRingkasan(KapasitasHarian kapasitas) {
    final batas = kapasitas.kapasitasHarianKg;
    final terpakai = kapasitas.terpakaiKg;
    final sisa = kapasitas.sisaKg;

    final progres = batas == null || batas <= 0
        ? 0.0
        : (terpakai / batas).clamp(0.0, 1.0).toDouble();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.putih,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ringkasan Kapasitas Hari Ini',
            style: AppFonts.heading(size: 17),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _itemRingkasan(
                  'Kapasitas',
                  batas == null ? 'Belum diatur' : '${_formatKg(batas)} kg',
                ),
              ),
              Expanded(
                child: _itemRingkasan(
                  'Terpakai',
                  '${_formatKg(terpakai)} kg',
                ),
              ),
              Expanded(
                child: _itemRingkasan(
                  'Tersisa',
                  sisa == null ? '-' : '${_formatKg(sisa)} kg',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progres,
              minHeight: 9,
              backgroundColor: AppColors.border,
              color: progres >= 1
                  ? AppColors.merah
                  : AppColors.primary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            batas == null
                ? 'Silakan tentukan kapasitas harian laundry.'
                : kapasitas.slotTersedia
                    ? 'Kapasitas penjemputan masih tersedia.'
                    : 'Kapasitas penjemputan hari ini sudah penuh.',
            style: AppFonts.body(
              size: 12,
              color: batas == null
                  ? AppColors.teksAbu
                  : kapasitas.slotTersedia
                      ? AppColors.accent
                      : AppColors.merah,
              weight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Tanggal: ${kapasitas.tanggal}',
            style: AppFonts.body(
              size: 11,
              color: AppColors.teksAbu,
            ),
          ),
        ],
      ),
    );
  }

  Widget _itemRingkasan(String judul, String nilai) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          judul,
          style: AppFonts.body(
            size: 11,
            color: AppColors.teksAbu,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          nilai,
          style: AppFonts.heading(size: 14),
        ),
      ],
    );
  }

  Widget _kartuPengaturan() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.putih,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Batas Kapasitas Harian',
            style: AppFonts.heading(size: 17),
          ),
          const SizedBox(height: 8),
          Text(
            'Tentukan jumlah maksimal berat cucian yang dapat diterima per hari.',
            style: AppFonts.body(
              size: 12,
              color: AppColors.teksAbu,
            ),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: kapasitasController,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
            inputFormatters: [
              FilteringTextInputFormatter.allow(
                RegExp(r'[0-9,.]'),
              ),
            ],
            decoration: const InputDecoration(
              labelText: 'Kapasitas Maksimal',
              hintText: 'Contoh: 20',
              suffixText: 'kg / hari',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Isi 0 kg untuk menutup seluruh kapasitas penjemputan.',
            style: AppFonts.body(
              size: 11,
              color: AppColors.teksAbu,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: controller.sedangMemperbarui
                  ? null
                  : _simpanKapasitas,
              icon: controller.sedangMemperbarui
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save_rounded),
              label: Text(
                controller.sedangMemperbarui
                    ? 'Menyimpan...'
                    : 'Simpan Kapasitas',
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan Kapasitas'),
        actions: [
          IconButton(
            onPressed: _muatKapasitas,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Muat Ulang',
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: controller,
        builder: (context, child) {
          if (controller.sedangMemuatKapasitas &&
              controller.kapasitas == null) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          return RefreshIndicator(
            onRefresh: _muatKapasitas,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (controller.pesanError != null) ...[
                  Text(
                    controller.pesanError!,
                    style: AppFonts.body(
                      color: AppColors.merah,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (controller.kapasitas != null)
                  _kartuRingkasan(controller.kapasitas!),
                if (controller.kapasitas == null)
                  const Text(
                    'Data kapasitas belum tersedia.',
                    textAlign: TextAlign.center,
                  ),
                const SizedBox(height: 16),
                _kartuPengaturan(),
              ],
            ),
          );
        },
      ),
    );
  }
}
