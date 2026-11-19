import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_fonts.dart';
import '../utils/cetak_struk_pdf.dart';

class RiwayatPesananPage extends StatefulWidget {
  const RiwayatPesananPage({super.key});

  @override
  State<RiwayatPesananPage> createState() => _RiwayatPesananPageState();
}

class _RiwayatPesananPageState extends State<RiwayatPesananPage> {
  String filter = 'Semua';
  int? _printingIndex;

  final daftarPesanan = [
    {
      'laundry': 'Ilham Laundry',
      'layanan': 'Cuci Setrika · 4 kg',
      'tanggal': '2 November 2026',
      'harga': 'Rp38.000',
      'status': 'Sedang Dikerjakan',
    },
    {
      'laundry': 'Laundry Lauza',
      'layanan': 'Cuci Kiloan · 3 kg',
      'tanggal': '1 November 2026',
      'harga': 'Rp18.000',
      'status': 'Selesai',
    },
  ];

  Future<void> _cetakStruk(Map<String, String> pesanan, int index) async {
    if (_printingIndex != null) return;
    setState(() => _printingIndex = index);

    try {
      await cetakStrukRiwayatPdf(pesanan);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mencetak struk PDF: $e'),
          backgroundColor: AppColors.merah,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _printingIndex = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = daftarPesanan
        .where(
          (p) =>
              filter == 'Semua' ||
              (filter == 'Diproses' && p['status'] != 'Selesai') ||
              (filter == 'Selesai' && p['status'] == 'Selesai'),
        )
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Pesanan')),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              children: ['Semua', 'Diproses', 'Selesai'].map((item) {
                final aktif = filter == item;
                return ChoiceChip(
                  label: Text(item),
                  selected: aktif,
                  showCheckmark: false,
                  labelStyle: AppFonts.body(
                    size: 13,
                    weight: FontWeight.w600,
                    color: aktif ? AppColors.putih : AppColors.teksAbu,
                  ),
                  onSelected: (_) => setState(() => filter = item),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: data.isEmpty
                  ? Center(
                      child: Text(
                        'Belum ada riwayat pesanan.',
                        style: AppFonts.body(color: AppColors.teksAbu),
                      ),
                    )
                  : ListView.builder(
                      itemCount: data.length,
                      itemBuilder: (context, index) {
                        final p = data[index];
                        final selesai = p['status'] == 'Selesai';
                        final warna = selesai
                            ? AppColors.accent
                            : AppColors.primary;
                        final sedangMencetak = _printingIndex == index;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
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
                                    width: 44,
                                    height: 44,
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          p['laundry']!,
                                          style: AppFonts.heading(size: 15),
                                        ),
                                        Text(
                                          p['tanggal']!,
                                          style: AppFonts.body(
                                            size: 12,
                                            color: AppColors.teksAbu,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: warna.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      selesai ? 'Selesai' : 'Diproses',
                                      style: AppFonts.body(
                                        size: 11,
                                        weight: FontWeight.w700,
                                        color: warna,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: Divider(
                                  height: 1,
                                  color: AppColors.border,
                                ),
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    p['layanan']!,
                                    style: AppFonts.body(
                                      size: 13,
                                      color: AppColors.teksAbu,
                                    ),
                                  ),
                                  Text(
                                    p['harga']!,
                                    style: AppFonts.heading(
                                      size: 15,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: sedangMencetak
                                      ? null
                                      : () => _cetakStruk(p, index),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.primary,
                                    side: const BorderSide(
                                      color: AppColors.primary,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  icon: sedangMencetak
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.picture_as_pdf_rounded,
                                          size: 18,
                                        ),
                                  label: Text(
                                    sedangMencetak
                                        ? 'Menyiapkan Struk...'
                                        : 'Cetak Struk PDF',
                                    style: AppFonts.body(
                                      size: 13,
                                      weight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
