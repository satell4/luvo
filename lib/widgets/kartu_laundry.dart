import 'package:flutter/material.dart';
import '../models/laundry.dart';
import '../theme/app_colors.dart';
import '../theme/app_fonts.dart';

class KartuLaundry extends StatelessWidget {
  final Laundry laundry;
  final VoidCallback onTap;

  const KartuLaundry({super.key, required this.laundry, required this.onTap});

  Widget _info(IconData ikon, String teks, Color warna) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(ikon, size: 16, color: warna),
        const SizedBox(width: 4),
        Text(teks, style: AppFonts.body(size: 12, color: AppColors.teksAbu)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final hargaMulai =
        laundry.layanan.isEmpty ? '-' : laundry.layanan.first.harga;
    final estimasi =
        laundry.layanan.isEmpty ? '-' : laundry.layanan.first.estimasi;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.putih,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 140,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primarySoft, Color(0xFFDDE1FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Stack(
                children: [
                  const Center(
                    child: Icon(
                      Icons.local_laundry_service_rounded,
                      size: 72,
                      color: AppColors.primary,
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.putih,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Buka ${laundry.jamOperasional}',
                        style: AppFonts.body(
                          size: 11,
                          weight: FontWeight.w600,
                          color: AppColors.accent,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    laundry.nama,
                    style: AppFonts.heading(size: 16),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  hargaMulai,
                  style: AppFonts.heading(size: 14, color: AppColors.primary),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              laundry.lokasi,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppFonts.body(size: 12, color: AppColors.teksAbu),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Divider(height: 1, color: AppColors.border),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _info(
                  Icons.star_rounded,
                  '${laundry.rating} rating',
                  AppColors.kuning,
                ),
                _info(
                  Icons.near_me_rounded,
                  '${laundry.jarakKm} km',
                  AppColors.accent,
                ),
                _info(Icons.schedule_rounded, estimasi, AppColors.primary),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
