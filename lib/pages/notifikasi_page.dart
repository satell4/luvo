import 'package:flutter/material.dart';
import '../models/notifikasi.dart';
import '../services/notifikasi_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_fonts.dart';
import 'status_pesanan_page.dart';

class NotifikasiPage extends StatefulWidget {
  const NotifikasiPage({super.key});

  @override
  State<NotifikasiPage> createState() => _NotifikasiPageState();
}

class _NotifikasiPageState extends State<NotifikasiPage> {
  bool hanyaBelumDibaca = false;

  String _formatWaktuRelatif(DateTime dt) {
    final now = DateTime.now();
    final beda = now.difference(dt);

    if (beda.inMinutes < 1) {
      return 'Baru saja';
    } else if (beda.inMinutes < 60) {
      return '${beda.inMinutes} mnt lalu';
    } else if (beda.inHours < 24) {
      return '${beda.inHours} jam lalu';
    } else if (beda.inDays == 1) {
      return 'Kemarin';
    } else if (beda.inDays < 7) {
      return '${beda.inDays} hari lalu';
    } else {
      return '${dt.day}/${dt.month}/${dt.year}';
    }
  }

  IconData _ikonTipe(TipeNotifikasi tipe) {
    switch (tipe) {
      case TipeNotifikasi.konfirmasi:
        return Icons.check_circle_rounded;
      case TipeNotifikasi.perubahanStatus:
        return Icons.sync_alt_rounded;
      case TipeNotifikasi.pesananBaru:
        return Icons.shopping_bag_rounded;
      case TipeNotifikasi.ditolak:
        return Icons.cancel_rounded;
      case TipeNotifikasi.info:
        return Icons.notifications_rounded;
    }
  }

  Color _warnaTipe(TipeNotifikasi tipe) {
    switch (tipe) {
      case TipeNotifikasi.konfirmasi:
        return AppColors.accent;
      case TipeNotifikasi.perubahanStatus:
        return AppColors.primary;
      case TipeNotifikasi.pesananBaru:
        return AppColors.kuning;
      case TipeNotifikasi.ditolak:
        return AppColors.merah;
      case TipeNotifikasi.info:
        return const Color(0xFF64748B);
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = NotifikasiService.instance;

    return AnimatedBuilder(
      animation: service,
      builder: (context, _) {
        final semuaNotif = service.daftar;
        final listTampil = hanyaBelumDibaca
            ? semuaNotif.where((n) => !n.dibaca).toList()
            : semuaNotif;

        final belumDibacaCount = service.jumlahBelumDibaca;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.putih,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: AppColors.teks, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              'Notifikasi',
              style: AppFonts.heading(size: 18, weight: FontWeight.w700),
            ),
            actions: [
              if (belumDibacaCount > 0)
                TextButton(
                  onPressed: () {
                    service.tandaiSemuaDibaca();
                  },
                  child: Text(
                    'Tandai dibaca',
                    style: AppFonts.body(
                      size: 13,
                      weight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
            ],
          ),
          body: Column(
            children: [
              // Filter bar
              Container(
                color: AppColors.putih,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    ChoiceChip(
                      label: Text(
                        'Semua (${semuaNotif.length})',
                        style: AppFonts.body(
                          size: 12,
                          weight: !hanyaBelumDibaca
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: !hanyaBelumDibaca
                              ? AppColors.primary
                              : AppColors.teksAbu,
                        ),
                      ),
                      selected: !hanyaBelumDibaca,
                      selectedColor: AppColors.primarySoft,
                      backgroundColor: AppColors.background,
                      side: BorderSide(
                        color: !hanyaBelumDibaca
                            ? AppColors.primary
                            : AppColors.border,
                      ),
                      onSelected: (val) {
                        if (val) setState(() => hanyaBelumDibaca = false);
                      },
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text(
                        'Belum Dibaca ($belumDibacaCount)',
                        style: AppFonts.body(
                          size: 12,
                          weight: hanyaBelumDibaca
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: hanyaBelumDibaca
                              ? AppColors.primary
                              : AppColors.teksAbu,
                        ),
                      ),
                      selected: hanyaBelumDibaca,
                      selectedColor: AppColors.primarySoft,
                      backgroundColor: AppColors.background,
                      side: BorderSide(
                        color: hanyaBelumDibaca
                            ? AppColors.primary
                            : AppColors.border,
                      ),
                      onSelected: (val) {
                        if (val) setState(() => hanyaBelumDibaca = true);
                      },
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, thickness: 1, color: AppColors.border),

              // Daftar notifikasi
              Expanded(
                child: listTampil.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: const BoxDecoration(
                                color: AppColors.primarySoft,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.notifications_off_rounded,
                                size: 40,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              hanyaBelumDibaca
                                  ? 'Tidak ada notifikasi belum dibaca'
                                  : 'Belum ada notifikasi',
                              style: AppFonts.heading(
                                size: 16,
                                weight: FontWeight.w700,
                                color: AppColors.teks,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Pemberitahuan status pesanan Anda\nakan muncul di sini.',
                              textAlign: TextAlign.center,
                              style: AppFonts.body(
                                size: 13,
                                color: AppColors.teksAbu,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        itemCount: listTampil.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final item = listTampil[index];
                          final warna = _warnaTipe(item.tipe);
                          final ikon = _ikonTipe(item.tipe);

                          return Dismissible(
                            key: Key(item.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              decoration: BoxDecoration(
                                color: AppColors.merah,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(Icons.delete_outline_rounded,
                                  color: Colors.white, size: 24),
                            ),
                            onDismissed: (_) {
                              service.hapusNotifikasi(item.id);
                            },
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () {
                                service.tandaiDibaca(item.id);
                                if (item.pesananId != null) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const StatusPesananPage(),
                                    ),
                                  );
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: item.dibaca
                                      ? AppColors.putih
                                      : const Color(0xFFF0F4FF),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: item.dibaca
                                        ? AppColors.border
                                        : AppColors.primary.withValues(alpha: 0.3),
                                    width: item.dibaca ? 1 : 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.03),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Ikon Tipe
                                    Container(
                                      width: 42,
                                      height: 42,
                                      decoration: BoxDecoration(
                                        color: warna.withValues(alpha: 0.12),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(ikon, color: warna, size: 22),
                                    ),
                                    const SizedBox(width: 12),

                                    // Konten Teks
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  item.judul,
                                                  style: AppFonts.body(
                                                    size: 14,
                                                    weight: item.dibaca
                                                        ? FontWeight.w600
                                                        : FontWeight.w700,
                                                    color: AppColors.teks,
                                                  ),
                                                ),
                                              ),
                                              if (!item.dibaca)
                                                Container(
                                                  width: 8,
                                                  height: 8,
                                                  margin: const EdgeInsets.only(
                                                      left: 6),
                                                  decoration:
                                                      const BoxDecoration(
                                                    color: AppColors.primary,
                                                    shape: BoxShape.circle,
                                                  ),
                                                ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            item.pesan,
                                            style: AppFonts.body(
                                              size: 12,
                                              color: AppColors.teksAbu,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Row(
                                            children: [
                                              Icon(
                                                Icons.access_time_rounded,
                                                size: 12,
                                                color: AppColors.teksAbu
                                                    .withValues(alpha: 0.7),
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                _formatWaktuRelatif(item.waktu),
                                                style: AppFonts.body(
                                                  size: 11,
                                                  color: AppColors.teksAbu
                                                      .withValues(alpha: 0.8),
                                                ),
                                              ),
                                              if (item.pesananId != null) ...[
                                                const SizedBox(width: 12),
                                                Text(
                                                  'Lihat Detail →',
                                                  style: AppFonts.body(
                                                    size: 11,
                                                    weight: FontWeight.w600,
                                                    color: AppColors.primary,
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
