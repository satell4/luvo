import 'package:flutter/material.dart';

import '../controllers/auth_controller.dart';
import '../widgets/navbar.dart';
import '../data/katalog_laundry_repository.dart';
import '../theme/app_colors.dart';
import '../theme/app_fonts.dart';
import '../models/laundry.dart';
import '../models/pesanan.dart';
import '../data/dummy_pesanan.dart';
import '../utils/format_rupiah.dart';
import '../services/pesanan_service.dart';
import 'order_menu_page.dart';
import 'detail_laundry_page.dart';
import 'buat_pesanan_page.dart';
import 'konfirmasi_pesanan_mitra_page.dart';
import 'profile_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;

  final user = AuthController.instance.currentUser;

  final _repository = const KatalogLaundryRepository();
  late Future<List<Laundry>> _katalog;

  void _bukaDetail(Laundry laundry) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailLaundryPage(laundry: laundry),
      ),
    );
  }

  List<Pesanan> semuaPesanan = [];
  bool memuatPesanan = false;
  String? galatPesanan;

  @override
  void initState() {
    super.initState();
    if (user?.role == 'merchant') {
      muatPesanan();
    } else {
      _katalog = _repository.ambilKatalog();
    }
  }

  Future<void> muatPesanan() async {
    setState(() {
      memuatPesanan = true;
      galatPesanan = null;
    });

    try {
      final List<Pesanan> hasil = await PesananService.ambilSemuaPesanan();
      if (!mounted) return;
      setState(() {
        semuaPesanan = hasil;
      });
    } catch (galat) {
      if (!mounted) return;
      setState(() {
        galatPesanan = PesananService.pesanGagal(galat);
      });
    } finally {
      if (mounted) {
        setState(() {
          memuatPesanan = false;
        });
      }
    }
  }

  List<Pesanan> get pesananHariIni {
    final DateTime sekarang = DateTime.now();
    return semuaPesanan.where((p) {
      final DateTime? tanggal = p.dibuatPada;
      return tanggal != null &&
          tanggal.year == sekarang.year &&
          tanggal.month == sekarang.month &&
          tanggal.day == sekarang.day;
    }).toList();
  }

  List<Pesanan> get pesananMasuk {
    return semuaPesanan
        .where((p) => p.status == StatusPesanan.menungguKonfirmasi)
        .toList();
  }

  Widget _header(bool isMerchant) {
    return Row(
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: AppColors.primarySoft,
          child: Icon(
            isMerchant ? Icons.storefront_rounded : Icons.person_rounded,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Selamat Datang',
                style: AppFonts.body(size: 12, color: AppColors.teksAbu),
              ),
              Text(
                user?.name ?? 'Pengguna',
                style: AppFonts.heading(size: 17),
                overflow: TextOverflow.ellipsis,
              ),
              Row(
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    size: 14,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 2),
                  Flexible(
                    child: Text(
                      'Bandung, Jawa Barat',
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.body(size: 12, weight: FontWeight.w600),
                    ),
                  ),
                  const Icon(Icons.keyboard_arrow_down_rounded, size: 16),
                ],
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.putih,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.border),
          ),
          child: Stack(
            children: [
              IconButton(
                onPressed: () {},
                icon: const Icon(
                  Icons.notifications_none_rounded,
                  color: AppColors.teks,
                ),
              ),
              Positioned(
                top: 12,
                right: 13,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.merah,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _judulPesananMasuk() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            'Pesanan Masuk',
            overflow: TextOverflow.ellipsis,
            style: AppFonts.heading(size: 17),
          ),
        ),
        GestureDetector(
          onTap: memuatPesanan ? null : muatPesanan,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                memuatPesanan
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      )
                    : const Icon(
                        Icons.refresh_rounded,
                        size: 16,
                        color: AppColors.primary,
                      ),
                const SizedBox(width: 6),
                Text(
                  memuatPesanan
                      ? 'Memuat...'
                      : '${pesananMasuk.length} menunggu',
                  style: AppFonts.body(
                    size: 12,
                    weight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _judulBagian(String judul, String keterangan) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(judul, style: AppFonts.heading(size: 17)),
        Text(
          keterangan,
          style: AppFonts.body(
            size: 12,
            weight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }

  Widget _kartuPesananMasuk(Pesanan pesanan) {
    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => KonfirmasiPesananMitraPage(pesanan: pesanan),
          ),
        );
        muatPesanan();
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.putih,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.receipt_long_rounded,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pesanan.namaPelanggan,
                    style: AppFonts.heading(size: 15),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${pesanan.layanan.nama} · ${pesanan.beratKg} kg',
                    style: AppFonts.body(size: 12, color: AppColors.teksAbu),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accentSoft,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Jemput ${pesanan.jamJemput}',
                      style: AppFonts.body(
                        size: 11,
                        weight: FontWeight.w600,
                        color: AppColors.accent,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.teksAbu),
          ],
        ),
      ),
    );
  }

  int _totalPesanan(Pesanan pesanan) {
    final biayaLayanan = (pesanan.layanan.hargaPerKg * pesanan.beratKg).round();
    final biayaAntar = (tarifAntarJemputPerKm * pesanan.jarakKm).round();
    return biayaLayanan + biayaAntar;
  }

  void _lihatDetailPemasukan(List<Pesanan> pesanan, int total) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Pemasukan Hari Ini'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ...pesanan.map(
                (p) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(p.namaPelanggan),
                      Text(formatRupiah(_totalPesanan(p))),
                    ],
                  ),
                ),
              ),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    formatRupiah(total),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  Widget _kartuRingkasan({
    required String label,
    required String nilai,
    required IconData ikon,
    required Color warna,
    VoidCallback? onTap,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.putih,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: warna.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(ikon, color: warna, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppFonts.body(size: 12, color: AppColors.teksAbu),
                ),
                const SizedBox(height: 2),
                Text(nilai, style: AppFonts.heading(size: 18)),
              ],
            ),
          ),
          if (onTap != null)
            GestureDetector(
              onTap: onTap,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Lihat detail',
                  style: AppFonts.body(
                    size: 11,
                    weight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _ringkasanMerchant() {
    final List<Pesanan> hariIni = pesananHariIni;
    final List<Pesanan> diterima = hariIni
        .where((p) => p.status == StatusPesanan.diterima)
        .toList();

    int totalPemasukan = 0;
    for (final p in diterima) {
      totalPemasukan += _totalPesanan(p);
    }

    return Column(
      children: [
        _kartuRingkasan(
          label: 'Pesanan masuk hari ini',
          nilai: '${hariIni.length} pesanan',
          ikon: Icons.inventory_2_rounded,
          warna: AppColors.primary,
        ),
        const SizedBox(height: 14),
        _kartuRingkasan(
          label: 'Total pemasukan hari ini',
          nilai: formatRupiah(totalPemasukan),
          ikon: Icons.account_balance_wallet_rounded,
          warna: AppColors.accent,
          onTap: () => _lihatDetailPemasukan(diterima, totalPemasukan),
        ),
      ],
    );
  }

  Widget _keteranganPesanan(IconData ikon, String teks) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Icon(ikon, size: 44, color: AppColors.teksAbu),
          const SizedBox(height: 8),
          Text(
            teks,
            textAlign: TextAlign.center,
            style: AppFonts.body(color: AppColors.teksAbu),
          ),
        ],
      ),
    );
  }

  List<Widget> _daftarPesananMasuk() {
    final List<Pesanan> pesanan = pesananMasuk;

    if (memuatPesanan && semuaPesanan.isEmpty) {
      return [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (galatPesanan != null) {
      return [
        _keteranganPesanan(Icons.cloud_off_rounded, galatPesanan!),
        OutlinedButton(onPressed: muatPesanan, child: const Text('Coba Lagi')),
      ];
    }
    if (pesanan.isEmpty) {
      return [
        _keteranganPesanan(Icons.inbox_rounded, 'Belum ada pesanan masuk.'),
      ];
    }
    return pesanan.map(_kartuPesananMasuk).toList();
  }

  List<Widget> _buildMerchantHome() {
    return [
      _header(true),
      const SizedBox(height: 20),
      _ringkasanMerchant(),
      const SizedBox(height: 24),
      _judulPesananMasuk(),
      const SizedBox(height: 12),
      ..._daftarPesananMasuk(),
    ];
  }

  Widget _panelMitra(Laundry laundry) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppColors.gradien,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  laundry.nama,
                  style: AppFonts.heading(size: 22, color: AppColors.putih),
                ),
                const SizedBox(height: 4),
                Text(
                  'Jam operasional ${laundry.jamOperasional}',
                  style: AppFonts.body(size: 12, color: AppColors.putih),
                ),
                const SizedBox(height: 12),
                FilledButton.tonal(
                  onPressed:
                      laundry.layanan.any(
                        (layanan) => layanan.hargaPerKg != null,
                      )
                      ? () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BuatPesananPage(laundry: laundry),
                          ),
                        )
                      : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.putih,
                    foregroundColor: AppColors.primaryDark,
                  ),
                  child: Text(
                    'Buat Pesanan',
                    style: AppFonts.body(size: 12, weight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.primaryDark,
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
            child: Padding(
              padding: EdgeInsets.all(12),
              child: Icon(
                Icons.local_laundry_service_outlined,
                size: 32,
                color: AppColors.putih,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _aksiMitra(Laundry laundry) {
    final android = Theme.of(context).platform == TargetPlatform.android;

    return Card(
      color: AppColors.putih,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(
              Icons.receipt_long_outlined,
              color: AppColors.primary,
            ),
            title: Text(
              'Lihat layanan & harga',
              style: AppFonts.heading(size: 14),
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => _bukaDetail(laundry),
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          ListTile(
            leading: const Icon(
              Icons.location_on_outlined,
              color: AppColors.primary,
            ),
            title: Text('Lokasi mitra', style: AppFonts.heading(size: 14)),
            subtitle: Text(
              laundry.lokasi,
              style: AppFonts.body(size: 12, color: AppColors.teksAbu),
            ),
            trailing: Icon(
              android ? Icons.open_in_new : Icons.chevron_right_rounded,
            ),
            onTap: android
                ? () => DetailLaundryPage.bukaPeta(context, laundry)
                : () => _bukaDetail(laundry),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildUserHome(AsyncSnapshot<List<Laundry>> katalog) {
    final daftar = katalog.data ?? const <Laundry>[];

    return [
      _header(false),
      const SizedBox(height: 16),
      if (katalog.connectionState == ConnectionState.waiting)
        const Center(child: CircularProgressIndicator())
      else if (katalog.hasError)
        Column(
          children: [
            const Text('Informasi mitra gagal dimuat.'),
            TextButton(
              onPressed: () {
                setState(() => _katalog = _repository.ambilKatalog());
              },
              child: const Text('Coba lagi'),
            ),
          ],
        )
      else if (daftar.isEmpty)
        const Text('Belum ada mitra tersedia.')
      else
        for (final laundry in daftar) ...[
          _panelMitra(laundry),
          const SizedBox(height: 12),
          _aksiMitra(laundry),
          const SizedBox(height: 16),
        ],
      if (_repository.modeDemo) const Text('Data demo'),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final isMerchant = user?.role == 'merchant';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildHome(isMerchant),
          const OrderMenuPage(),
          const ProfilePage(),
        ],
      ),
      bottomNavigationBar: Navbar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }

  Widget _buildHome(bool isMerchant) {
    const padding = EdgeInsets.fromLTRB(20, 16, 20, 20);

    return SafeArea(
      child: isMerchant
          ? RefreshIndicator(
              onRefresh: muatPesanan,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: padding,
                children: _buildMerchantHome(),
              ),
            )
          : FutureBuilder<List<Laundry>>(
              future: _katalog,
              builder: (context, snapshot) => ListView(
                padding: padding,
                children: _buildUserHome(snapshot),
              ),
            ),
    );
  }
}
