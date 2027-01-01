import 'package:flutter/material.dart';

import '../../controllers/pesanan_controller.dart';
import '../../models/pesanan.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_fonts.dart';

List<StatusPesanan> statusSelanjutnya(StatusPesanan status) {
  switch (status) {
    case StatusPesanan.menungguKonfirmasi:
      return [];
    case StatusPesanan.diterima:
      return [StatusPesanan.dijemput];
    case StatusPesanan.dijemput:
      return [StatusPesanan.sedangDikerjakan];
    case StatusPesanan.sedangDikerjakan:
      return [StatusPesanan.siapDiantar];
    case StatusPesanan.siapDiantar:
      return [StatusPesanan.selesai];
    case StatusPesanan.selesai:
    case StatusPesanan.ditolak:
    case StatusPesanan.dibatalkan:
      return [];
  }
}

int langkahStatus(StatusPesanan status) {
  switch (status) {
    case StatusPesanan.menungguKonfirmasi:
    case StatusPesanan.diterima:
      return 0;
    case StatusPesanan.dijemput:
      return 1;
    case StatusPesanan.sedangDikerjakan:
      return 2;
    case StatusPesanan.siapDiantar:
      return 3;
    case StatusPesanan.selesai:
      return 4;
    case StatusPesanan.ditolak:
    case StatusPesanan.dibatalkan:
      return -1;
  }
}

String judulStatus(StatusPesanan status) {
  switch (status) {
    case StatusPesanan.menungguKonfirmasi:
      return 'Menunggu Konfirmasi';
    case StatusPesanan.diterima:
      return 'Pesanan Diterima';
    case StatusPesanan.dijemput:
      return 'Sedang Dijemput';
    case StatusPesanan.sedangDikerjakan:
      return 'Cucian Sedang Diproses';
    case StatusPesanan.siapDiantar:
      return 'Siap Diantar';
    case StatusPesanan.selesai:
      return 'Pesanan Selesai';
    case StatusPesanan.ditolak:
      return 'Pesanan Ditolak';
    case StatusPesanan.dibatalkan:
      return 'Pesanan Dibatalkan';
  }
}

String deskripsiStatus(StatusPesanan status) {
  switch (status) {
    case StatusPesanan.menungguKonfirmasi:
      return 'Pesananmu sedang menunggu konfirmasi dari mitra laundry.';
    case StatusPesanan.diterima:
      return 'Mitra telah menerima pesananmu dan akan segera memprosesnya.';
    case StatusPesanan.dijemput:
      return 'Pesananmu sedang dalam proses penjemputan.';
    case StatusPesanan.sedangDikerjakan:
      return 'Cucianmu sedang diproses oleh mitra laundry.';
    case StatusPesanan.siapDiantar:
      return 'Cucianmu sudah selesai dan siap untuk diantarkan.';
    case StatusPesanan.selesai:
      return 'Pesanan telah selesai. Terima kasih telah menggunakan Luvo.';
    case StatusPesanan.ditolak:
      return 'Pesanan tidak dapat diproses oleh mitra.';
    case StatusPesanan.dibatalkan:
      return 'Pesanan ini telah dibatalkan.';
  }
}

Color warnaStatus(StatusPesanan status) {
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

String formatTanggalStatus(String tanggal) {
  final hasil = DateTime.tryParse(tanggal);

  if (hasil == null) return tanggal;

  final hari = hasil.day.toString().padLeft(2, '0');
  final bulan = hasil.month.toString().padLeft(2, '0');

  return '$hari/$bulan/${hasil.year}';
}

String formatWaktuStatus(DateTime tanggal) {
  final lokal = tanggal.toLocal();

  final hari = lokal.day.toString().padLeft(2, '0');
  final bulan = lokal.month.toString().padLeft(2, '0');
  final jam = lokal.hour.toString().padLeft(2, '0');
  final menit = lokal.minute.toString().padLeft(2, '0');

  return '$hari/$bulan/${lokal.year} · $jam:$menit';
}

String formatBeratStatus(double berat) {
  return berat % 1 == 0 ? berat.toStringAsFixed(0) : berat.toStringAsFixed(1);
}

class StatusTrackingCard extends StatelessWidget {
  final Pesanan pesanan;
  final PesananController controller;
  final bool isMerchant;
  final bool sedangMemperbarui;
  final VoidCallback onUpdateStatus;

  const StatusTrackingCard({
    super.key,
    required this.pesanan,
    required this.controller,
    required this.isMerchant,
    required this.sedangMemperbarui,
    required this.onUpdateStatus,
  });

  Widget _progresPesanan(StatusPesanan status) {
    final langkah = langkahStatus(status);

    final tahapan = [
      {'nama': 'Pesanan', 'ikon': Icons.receipt_long_rounded},
      {'nama': 'Dijemput', 'ikon': Icons.two_wheeler_rounded},
      {'nama': 'Dicuci', 'ikon': Icons.local_laundry_service_rounded},
      {'nama': 'Diantar', 'ikon': Icons.local_shipping_rounded},
      {'nama': 'Selesai', 'ikon': Icons.check_rounded},
    ];

    if (langkah < 0) {
      return Text(
        'Proses pengerjaan dihentikan karena pesanan ${teksStatus(status).toLowerCase()}.',
        style: AppFonts.body(
          size: 12,
          color: warnaStatus(status),
          weight: FontWeight.w600,
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(tahapan.length * 2 - 1, (index) {
          if (index.isOdd) {
            final tahapKiri = index ~/ 2;

            return Container(
              width: 24,
              height: 3,
              color: langkah > tahapKiri
                  ? AppColors.primary
                  : AppColors.border,
            );
          }

          final tahapIndex = index ~/ 2;
          final aktif = langkah >= tahapIndex;
          final tahap = tahapan[tahapIndex];

          return SizedBox(
            width: 62,
            child: Column(
              children: [
                Container(
                  width: 35,
                  height: 35,
                  decoration: BoxDecoration(
                    color: aktif ? AppColors.primary : AppColors.border,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    tahap['ikon'] as IconData,
                    size: 18,
                    color: aktif ? Colors.white : AppColors.teksAbu,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  tahap['nama'] as String,
                  textAlign: TextAlign.center,
                  style: AppFonts.body(
                    size: 9,
                    weight: aktif ? FontWeight.w700 : FontWeight.w500,
                    color: aktif ? AppColors.primary : AppColors.teksAbu,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _barisDetail(IconData ikon, String judul, String isi) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(ikon, size: 17, color: AppColors.teksAbu),
          const SizedBox(width: 9),
          SizedBox(
            width: 96,
            child: Text(
              judul,
              style: AppFonts.body(size: 11, color: AppColors.teksAbu),
            ),
          ),
          Expanded(
            child: Text(
              isi,
              style: AppFonts.body(size: 11, weight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _riwayatStatus() {
    final riwayat = controller.riwayatStatus;

    if (controller.sedangMemuatRiwayat) {
      return const Center(child: CircularProgressIndicator());
    }

    if (riwayat.isEmpty) {
      return Text(
        'Belum ada riwayat perubahan status.',
        style: AppFonts.body(size: 12, color: AppColors.teksAbu),
      );
    }

    return Column(
      children: List.generate(riwayat.length, (index) {
        final item = riwayat[index];
        final terakhir = index == riwayat.length - 1;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 23,
                  height: 23,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.primary, width: 2),
                  ),
                  child: const Icon(
                    Icons.check,
                    size: 14,
                    color: Colors.white,
                  ),
                ),
                if (!terakhir)
                  Container(width: 2, height: 42, color: AppColors.border),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      teksStatus(item.status),
                      style: AppFonts.body(size: 12, weight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      formatWaktuStatus(item.dibuatPada),
                      style: AppFonts.body(
                        size: 10,
                        color: AppColors.teksAbu,
                      ),
                    ),
                    if (item.keterangan.isNotEmpty)
                      Text(
                        item.keterangan,
                        style: AppFonts.body(
                          size: 11,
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final status = pesanan.status;
    final warna = warnaStatus(status);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: const BoxDecoration(
        color: AppColors.putih,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  judulStatus(status),
                  style: AppFonts.heading(size: 19, color: warna),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.local_laundry_service_rounded,
                  color: AppColors.primary,
                  size: 25,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            'Laundry Lauza · Pesanan #${pesanan.id}',
            style: AppFonts.body(size: 12, color: AppColors.teksAbu),
          ),
          const SizedBox(height: 12),
          if (pesanan.estimasiSelesai.isNotEmpty)
            Row(
              children: [
                const Icon(
                  Icons.schedule_rounded,
                  size: 16,
                  color: AppColors.teksAbu,
                ),
                const SizedBox(width: 6),
                Text(
                  'Estimasi selesai ${formatTanggalStatus(pesanan.estimasiSelesai)}',
                  style: AppFonts.body(
                    size: 12,
                    color: AppColors.teks,
                    weight: FontWeight.w600,
                  ),
                ),
              ],
            )
          else
            Text(
              deskripsiStatus(status),
              style: AppFonts.body(size: 12, color: AppColors.teksAbu),
            ),
          if (pesanan.tambahanEstimasiHari > 0) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.kuning.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Estimasi ditambah ${pesanan.tambahanEstimasiHari} hari sesuai persetujuan overload.',
                style: AppFonts.body(
                  size: 11,
                  color: AppColors.teks,
                  weight: FontWeight.w600,
                ),
              ),
            ),
          ],
          const SizedBox(height: 22),
          _progresPesanan(status),
          const SizedBox(height: 18),
          Text(
            deskripsiStatus(status),
            style: AppFonts.body(size: 12, color: AppColors.teksAbu),
          ),
          const SizedBox(height: 24),
          const Divider(color: AppColors.border),
          const SizedBox(height: 14),
          Text('Mitra Laundry', style: AppFonts.heading(size: 16)),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.storefront_rounded,
                  color: AppColors.primary,
                  size: 27,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Laundry Lauza',
                      style: AppFonts.body(weight: FontWeight.w700, size: 14),
                    ),
                    Text(
                      pesanan.layanan.nama,
                      style: AppFonts.body(
                        size: 11,
                        color: AppColors.teksAbu,
                      ),
                    ),
                    Text(
                      '${formatBeratStatus(pesanan.beratKg)} kg',
                      style: AppFonts.body(
                        size: 11,
                        color: AppColors.teksAbu,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.accentSoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Mitra',
                  style: AppFonts.body(
                    size: 10,
                    color: AppColors.accent,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                _barisDetail(
                  Icons.person_outline_rounded,
                  'Pelanggan',
                  pesanan.namaPelanggan,
                ),
                _barisDetail(
                  Icons.location_on_outlined,
                  'Alamat Jemput',
                  pesanan.alamat,
                ),
                _barisDetail(
                  Icons.event_outlined,
                  'Tanggal Jemput',
                  formatTanggalStatus(
                    pesanan.tanggalJemput.toIso8601String(),
                  ),
                ),
                _barisDetail(
                  Icons.access_time_rounded,
                  'Jam Jemput',
                  pesanan.jamJemput,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text('Riwayat Status', style: AppFonts.heading(size: 16)),
          const SizedBox(height: 14),
          _riwayatStatus(),
          if (isMerchant && statusSelanjutnya(status).isNotEmpty) ...[
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: sedangMemperbarui ? null : onUpdateStatus,
                icon: sedangMemperbarui
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.update_rounded),
                label: Text(
                  sedangMemperbarui
                      ? 'Menyimpan...'
                      : 'Perbarui Status Pesanan',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
