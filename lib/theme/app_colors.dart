import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF6366F1);
  static const Color primaryDark = Color(0xFF4F46E5);
  static const Color primarySoft = Color(0xFFEEF0FF);
  static const Color accent = Color(0xFF10B981);
  static const Color secondary = Color(0xFF10B981);
  static const Color accentSoft = Color(0xFFD1FAE5);
  static const Color background = Color(0xFFF6F7FB);
  static const Color putih = Colors.white;
  static const Color teks = Color(0xFF1F2937);
  static const Color text = teks;
  static const Color teksAbu = Color(0xFF6B7280);
  static const Color border = Color(0xFFE5E7EB);
  static const Color merah = Color(0xFFEF4444);
  static const Color kuning = Color(0xFFF59E0B);

  static const LinearGradient gradien = LinearGradient(
    colors: [primary, primaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
