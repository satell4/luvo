import 'package:flutter/material.dart';

import '../models/pesanan.dart';
import '../theme/app_colors.dart';
import '../utils/format_rupiah.dart';

class PilihanLayanan extends StatelessWidget {
  final LayananPesanan layanan;
  final bool dipilih;
  final VoidCallback onTap;

  const PilihanLayanan({
    super.key,
    required this.layanan,
    required this.dipilih,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: dipilih ? AppColors.primarySoft : AppColors.putih,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: dipilih ? AppColors.primary : AppColors.border,
            width: dipilih ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: dipilih ? AppColors.primary : AppColors.primarySoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                layanan.ikon,
                color: dipilih ? AppColors.putih : AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    layanan.nama,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    layanan.deskripsi,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.teksAbu,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${formatRupiah(layanan.hargaPerKg)}/kg  •  ${layanan.estimasi}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              dipilih ? Icons.check_circle_rounded : Icons.circle_outlined,
              color: dipilih ? AppColors.primary : AppColors.border,
            ),
          ],
        ),
      ),
    );
  }
}
