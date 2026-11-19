import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../theme/app_fonts.dart';
import '../models/laundry.dart';
import '../data/katalog_laundry_repository.dart';
import 'buat_pesanan_page.dart';

class DetailLaundryPage extends StatefulWidget {
  final int laundryId;
  final KatalogLaundryRepository repository;

  const DetailLaundryPage({
    super.key,
    required this.laundryId,
    this.repository = const KatalogLaundryRepository(),
  });

  @override
  State<DetailLaundryPage> createState() => _DetailLaundryPageState();

  static const _maps = MethodChannel('luvo/maps');

  static Future<void> bukaPeta(BuildContext context, Laundry laundry) async {
    final latitude = laundry.latitude;
    final longitude = laundry.longitude;
    final query = latitude != null && longitude != null
        ? '$latitude,$longitude'
        : '${laundry.nama}, ${laundry.lokasi}';

    try {
      await _maps.invokeMethod<void>('openLaundryLocation', {'query': query});
    } on PlatformException {
      if (context.mounted) _tampilkanGagalBukaPeta(context);
    } on MissingPluginException {
      if (context.mounted) _tampilkanGagalBukaPeta(context);
    }
  }

  static void _tampilkanGagalBukaPeta(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Google Maps tidak dapat dibuka.')),
    );
  }
}

class _DetailLaundryPageState extends State<DetailLaundryPage> {
  late Future<Laundry> _detail = _muatDetail();

  Future<Laundry> _muatDetail() {
    return widget.repository.ambilDetail(widget.laundryId);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Laundry>(
      future: _detail,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail Laundry')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        final laundry = snapshot.data;
        if (snapshot.hasError || laundry == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail Laundry')),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Detail laundry gagal dimuat.'),
                  TextButton(
                    onPressed: () => setState(() {
                      _detail = _muatDetail();
                    }),
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            ),
          );
        }
        return _DetailLaundryContent(laundry: laundry);
      },
    );
  }
}

class _DetailLaundryContent extends StatelessWidget {
  final Laundry laundry;

  const _DetailLaundryContent({required this.laundry});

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
            onPressed:
                !laundry.layanan.any((layanan) => layanan.hargaPerKg != null)
                ? null
                : () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BuatPesananPage(laundry: laundry),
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
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(laundry.nama, style: AppFonts.heading(size: 24)),
                  const SizedBox(height: 8),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.schedule_rounded),
                    title: const Text('Jam operasional'),
                    subtitle: Text(laundry.jamOperasional),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.location_on_rounded),
                    title: const Text('Alamat'),
                    subtitle: Text(laundry.lokasi),
                  ),
                  if (Theme.of(context).platform == TargetPlatform.android)
                    OutlinedButton.icon(
                      onPressed: () =>
                          DetailLaundryPage.bukaPeta(context, laundry),
                      icon: const Icon(Icons.map_outlined),
                      label: const Text('Buka di Google Maps'),
                    ),
                ],
              ),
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
