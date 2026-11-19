import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_fonts.dart';
import '../models/laundry.dart';
import 'buat_pesanan_page.dart';

class DetailLaundryPage extends StatelessWidget {
  final Laundry laundry;

  const DetailLaundryPage({super.key, required this.laundry});

  Widget _infoChip(IconData ikon, String teks, Color warna) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.putih,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Icon(ikon, color: warna, size: 20),
            const SizedBox(height: 4),
            Text(
              teks,
              style: AppFonts.body(size: 12, weight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kartuLayanan(Layanan layanan) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.putih,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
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
                Text(layanan.nama, style: AppFonts.heading(size: 15)),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 14,
                      color: AppColors.teksAbu,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Estimasi ${layanan.estimasi}',
                      style: AppFonts.body(size: 12, color: AppColors.teksAbu),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              layanan.harga,
              style: AppFonts.body(
                size: 12,
                weight: FontWeight.w700,
                color: AppColors.primary,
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
      appBar: AppBar(title: const Text('Detail Laundry')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const BuatPesananPage(),
                ),
              );
            },
            child: const Text('Buat Pesanan'),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        children: [
          Container(
            height: 180,
            decoration: BoxDecoration(
              gradient: AppColors.gradien,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -20,
                  bottom: -20,
                  child: Icon(
                    Icons.local_laundry_service_rounded,
                    size: 170,
                    color: AppColors.putih.withValues(alpha: 0.15),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Buka sekarang',
                          style: AppFonts.body(
                            size: 11,
                            weight: FontWeight.w700,
                            color: AppColors.putih,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        laundry.nama,
                        style: AppFonts.heading(size: 24, color: AppColors.putih),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _infoChip(Icons.star_rounded, '${laundry.rating}', AppColors.kuning),
              const SizedBox(width: 10),
              _infoChip(
                Icons.near_me_rounded,
                '${laundry.jarakKm} km',
                AppColors.accent,
              ),
              const SizedBox(width: 10),
              _infoChip(
                Icons.schedule_rounded,
                laundry.jamOperasional,
                AppColors.primary,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.putih,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on_rounded, color: AppColors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    laundry.lokasi,
                    style: AppFonts.body(size: 13, color: AppColors.teksAbu),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('Daftar Layanan', style: AppFonts.heading(size: 17)),
          const SizedBox(height: 12),
          if (laundry.layanan.isEmpty)
            Text(
              'Belum ada layanan',
              style: AppFonts.body(color: AppColors.teksAbu),
            ),
          for (final layanan in laundry.layanan) _kartuLayanan(layanan),
        ],
      ),
    );
  }
}
