import 'package:flutter/material.dart';
import '../controllers/auth_controller.dart';
import '../models/notifikasi.dart';
import '../services/notifikasi_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_fonts.dart';

class StatusPesananPage extends StatefulWidget {
  const StatusPesananPage({super.key});

  @override
  State<StatusPesananPage> createState() => _StatusPesananPageState();
}

class _StatusPesananPageState extends State<StatusPesananPage> {
  int currentStep = 3;

  final status = [
    'Menunggu Konfirmasi',
    'Diterima',
    'Dijemput',
    'Sedang Dikerjakan',
    'Siap Diantar',
    'Selesai',
  ];

  final waktu = [
    'Sen, 2 Nov · 08.45',
    'Sen, 2 Nov · 08.52',
    'Sen, 2 Nov · 09.30',
    'Sen, 2 Nov · 11.10',
    'Sel, 3 Nov · 15.30',
    'Sel, 3 Nov · 16.00',
  ];

  final List<Map<String, dynamic>> tahapRingkas = [
    {'label': 'Dijemput', 'ikon': Icons.two_wheeler_rounded, 'step': 2},
    {'label': 'Dicuci', 'ikon': Icons.local_laundry_service_rounded, 'step': 3},
    {'label': 'Diantar', 'ikon': Icons.local_shipping_rounded, 'step': 4},
    {'label': 'Selesai', 'ikon': Icons.check_rounded, 'step': 5},
  ];

  void _maju() {
    if (currentStep < status.length - 1) {
      setState(() => currentStep++);
      final statusBaru = status[currentStep];
      NotifikasiService.instance.tambahNotifikasi(
        judul: 'Status Pesanan: $statusBaru',
        pesan: 'Pesanan laundry Anda kini berada pada tahap "$statusBaru".',
        tipe: statusBaru == 'Selesai'
            ? TipeNotifikasi.konfirmasi
            : TipeNotifikasi.perubahanStatus,
        pesananId: 101,
        context: context,
      );
    }
  }

  Widget _progresRingkas() {
    return Row(
      children: List.generate(tahapRingkas.length * 2 - 1, (i) {
        if (i.isOdd) {
          final tahapKiri = tahapRingkas[i ~/ 2]['step'] as int;
          return Expanded(
            child: Container(
              height: 3,
              color: currentStep > tahapKiri
                  ? AppColors.primary
                  : AppColors.border,
            ),
          );
        }
        final tahap = tahapRingkas[i ~/ 2];
        final aktif = currentStep >= (tahap['step'] as int);
        return Column(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: aktif ? AppColors.primary : AppColors.putih,
                shape: BoxShape.circle,
                border: Border.all(
                  color: aktif ? AppColors.primary : AppColors.border,
                  width: 2,
                ),
              ),
              child: Icon(
                tahap['ikon'] as IconData,
                size: 18,
                color: aktif ? AppColors.putih : AppColors.teksAbu,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              tahap['label'] as String,
              style: AppFonts.body(
                size: 11,
                weight: aktif ? FontWeight.w700 : FontWeight.w500,
                color: aktif ? AppColors.primary : AppColors.teksAbu,
              ),
            ),
          ],
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMerchant = AuthController.instance.currentUser?.role == 'merchant';

    return Scaffold(
      appBar: AppBar(title: const Text('Status Pesanan')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.putih,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            status[currentStep],
                            style: AppFonts.heading(size: 17),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Ilham Laundry · ${waktu[currentStep]}',
                            style: AppFonts.body(
                              size: 12,
                              color: AppColors.teksAbu,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.local_laundry_service_rounded,
                        color: AppColors.primary,
                        size: 28,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _progresRingkas(),
                const SizedBox(height: 16),
                Text(
                  'Cucianmu sedang diproses oleh mitra laundry.',
                  style: AppFonts.body(size: 12, color: AppColors.teksAbu),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('Riwayat Status', style: AppFonts.heading(size: 17)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.putih,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: List.generate(status.length, (i) {
                final selesai = i <= currentStep;

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: selesai
                                ? AppColors.primary
                                : AppColors.putih,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: selesai
                                  ? AppColors.primary
                                  : AppColors.border,
                              width: 2,
                            ),
                          ),
                          child: i < currentStep
                              ? const Icon(
                                  Icons.check_rounded,
                                  size: 14,
                                  color: AppColors.putih,
                                )
                              : null,
                        ),
                        if (i < status.length - 1)
                          Container(
                            width: 2,
                            height: 30,
                            color: i < currentStep
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              status[i],
                              style: AppFonts.body(
                                weight: i == currentStep
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: i == currentStep
                                    ? AppColors.primary
                                    : selesai
                                        ? AppColors.teks
                                        : AppColors.teksAbu,
                              ),
                            ),
                            if (selesai)
                              Text(
                                waktu[i],
                                style: AppFonts.body(
                                  size: 12,
                                  color: AppColors.teksAbu,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
          if (isMerchant) ...[
            const SizedBox(height: 20),
            currentStep == status.length - 1
                ? Center(
                    child: Text(
                      'Pesanan selesai',
                      style: AppFonts.body(
                        weight: FontWeight.w700,
                        color: AppColors.accent,
                      ),
                    ),
                  )
                : ElevatedButton(
                    onPressed: _maju,
                    child: const Text('Perbarui Status'),
                  ),
          ],
        ],
      ),
    );
  }
}
