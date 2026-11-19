import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';

class KartuBagian extends StatelessWidget {
  final String judul;
  final IconData ikon;
  final Widget isi;

  const KartuBagian({
    super.key,
    required this.judul,
    required this.ikon,
    required this.isi,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(ikon, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 10),
              Text(
                judul,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.teks,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          isi,
        ],
      ),
    );
  }
}
