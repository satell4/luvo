import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_fonts.dart';
import 'status_pesanan_page.dart';
import 'riwayat_pesanan_page.dart';

class OrderMenuPage extends StatelessWidget {
  const OrderMenuPage({super.key});

  void _bukaHalaman(BuildContext context, Widget halaman) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => halaman));
  }

  @override
  Widget build(BuildContext context) {
    final menu = [
      {
        'judul': 'Status Pesanan',
        'deskripsi': 'Pantau proses pesanan laundry',
        'icon': Icons.local_shipping_rounded,
        'halaman': const StatusPesananPage(),
      },
      {
        'judul': 'Riwayat Pesanan',
        'deskripsi': 'Lihat daftar pesanan sebelumnya',
        'icon': Icons.history_rounded,
        'halaman': const RiwayatPesananPage(),
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pesanan'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        children: [
          Text('Menu Pesanan', style: AppFonts.heading(size: 22)),
          const SizedBox(height: 4),
          Text(
            'Pilih fitur pesanan yang ingin kamu buka.',
            style: AppFonts.body(color: AppColors.teksAbu),
          ),
          const SizedBox(height: 20),
          ...menu.map(
            (item) => GestureDetector(
              onTap: () => _bukaHalaman(context, item['halaman'] as Widget),
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.putih,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        item['icon'] as IconData,
                        color: AppColors.primary,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['judul'] as String,
                            style: AppFonts.heading(size: 15),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item['deskripsi'] as String,
                            style: AppFonts.body(
                              size: 12,
                              color: AppColors.teksAbu,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: AppColors.background,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: AppColors.teks,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
