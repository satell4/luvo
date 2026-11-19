import 'package:flutter/material.dart';
import '../controllers/auth_controller.dart';
import 'package:flutter/services.dart';
import '../widgets/navbar.dart';
import '../data/katalog_laundry_repository.dart';
import '../theme/app_colors.dart';
import '../theme/app_fonts.dart';
import '../models/laundry.dart';
import '../models/pesanan.dart';
import '../data/dummy_pesanan.dart';
import '../utils/format_rupiah.dart';
import 'order_menu_page.dart';
import 'detail_laundry_page.dart';
import 'konfirmasi_pesanan_mitra_page.dart';
import 'profile_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;
  final TextEditingController searchC = TextEditingController();
  final FocusNode searchFocus = FocusNode();

  final user = AuthController.instance.currentUser;

  final _repository = const KatalogLaundryRepository();
  late Future<List<Laundry>> _katalog;

  @override
  void initState() {
    super.initState();
    if (user?.role != 'merchant') {
      _katalog = _repository.ambilKatalog();
    }
  }

  bool _mitraCocok(Laundry laundry, String kataKunci) {
    return laundry.nama.toLowerCase().contains(kataKunci) ||
        laundry.lokasi.toLowerCase().contains(kataKunci);
  }

  bool _layananCocok(Layanan layanan, String kataKunci) {
    return layanan.nama.toLowerCase().contains(kataKunci);
  }

  @override
  void dispose() {
    searchC.dispose();
    searchFocus.dispose();
    super.dispose();
  }

  void _bukaDetail(Laundry laundry) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailLaundryPage(laundry: laundry),
      ),
    );
  }

  List<Pesanan> get pesananMasuk => [
    Pesanan(
      namaPelanggan: namaPelangganDummy,
      alamat: alamatDummy,
      jarakKm: jarakDummy,
      layanan: daftarLayanan[1],
      beratKg: 3.5,
      catatan: 'Pisahkan pakaian putih',
      tanggalJemput: DateTime.now(),
      jamJemput: '08.00 - 10.00',
      jamAntar: jamAntarDefault,
    ),
  ];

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
                  Text(
                    'Bandung, Jawa Barat',
                    style: AppFonts.body(size: 12, weight: FontWeight.w600),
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
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => KonfirmasiPesananMitraPage(pesanan: pesanan),
        ),
      ),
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

  Widget _ringkasanMerchant(List<Pesanan> pesanan) {
    int totalPemasukan = 0;
    for (final p in pesanan) {
      totalPemasukan += _totalPesanan(p);
    }

    return Column(
      children: [
        _kartuRingkasan(
          label: 'Pesanan masuk hari ini',
          nilai: '${pesanan.length} pesanan',
          ikon: Icons.inventory_2_rounded,
          warna: AppColors.primary,
        ),
        const SizedBox(height: 14),
        _kartuRingkasan(
          label: 'Total pemasukan hari ini',
          nilai: formatRupiah(totalPemasukan),
          ikon: Icons.account_balance_wallet_rounded,
          warna: AppColors.accent,
          onTap: () => _lihatDetailPemasukan(pesanan, totalPemasukan),
        ),
      ],
    );
  }

  List<Widget> _buildMerchantHome() {
    final pesanan = pesananMasuk;
    return [
      _header(true),
      const SizedBox(height: 20),
      _ringkasanMerchant(pesanan),
      const SizedBox(height: 24),
      _judulBagian('Pesanan Masuk', '${pesanan.length} pesanan'),
      const SizedBox(height: 12),
      ...pesanan.map(_kartuPesananMasuk),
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
                  onPressed: () => _bukaDetail(laundry),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.putih,
                    foregroundColor: AppColors.primaryDark,
                  ),
                  child: Text(
                    'Lihat detail mitra',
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

  Widget _pintasanLayanan(String label, String kataKunci, IconData ikon) {
    return ChoiceChip(
      avatar: Icon(ikon, size: 16, color: AppColors.primaryDark),
      label: Text(label, style: AppFonts.body(size: 12)),
      selected: searchC.text.trim().toLowerCase() == kataKunci,
      selectedColor: AppColors.primarySoft,
      backgroundColor: AppColors.putih,
      side: const BorderSide(color: AppColors.border),
      showCheckmark: false,
      onSelected: (terpilih) {
        FocusScope.of(context).unfocus();
        setState(() => searchC.text = terpilih ? kataKunci : '');
      },
    );
  }

  Widget _barisLayanan(Laundry laundry, Layanan layanan) {
    return Card(
      color: AppColors.putih,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        leading: const DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          child: Padding(
            padding: EdgeInsets.all(9),
            child: Icon(
              Icons.local_laundry_service_rounded,
              size: 20,
              color: AppColors.primary,
            ),
          ),
        ),
        title: Text(layanan.nama, style: AppFonts.heading(size: 14)),
        subtitle: Text(
          'Estimasi ${layanan.estimasi}',
          style: AppFonts.body(size: 12, color: AppColors.teksAbu),
        ),
        trailing: Text(
          layanan.harga,
          style: AppFonts.body(
            size: 12,
            weight: FontWeight.w700,
            color: AppColors.primaryDark,
          ),
        ),
        onTap: () => _bukaDetail(laundry),
      ),
    );
  }

  List<Widget> _buildUserHome(AsyncSnapshot<List<Laundry>> katalog) {
    final kataKunci = searchC.text.trim().toLowerCase();
    final daftar = katalog.data ?? const <Laundry>[];
    final hasil = daftar
        .where(
          (laundry) =>
              _mitraCocok(laundry, kataKunci) ||
              laundry.layanan.any(
                (layanan) => _layananCocok(layanan, kataKunci),
              ),
        )
        .toList();
    return [
      _header(false),
      if (daftar.length == 1) ...[
        const SizedBox(height: 16),
        _panelMitra(daftar.single),
      ],
      const SizedBox(height: 20),
      TextField(
        controller: searchC,
        focusNode: searchFocus,
        onTap: () {
          searchFocus.requestFocus();
          SystemChannels.textInput.invokeMethod('TextInput.show');
        },
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          hintText: 'Cari layanan, laundry, atau lokasi',
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.primary,
          ),
          suffixIcon: searchC.text.isNotEmpty
              ? IconButton(
                  onPressed: () {
                    searchC.clear();
                    setState(() {});
                  },
                  icon: const Icon(Icons.close_rounded),
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
      if (daftar.any((laundry) => laundry.layanan.isNotEmpty)) ...[
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            _pintasanLayanan('Semua', '', Icons.grid_view_rounded),
            if (daftar.any(
              (laundry) => laundry.layanan.any(
                (layanan) => _layananCocok(layanan, 'cuci'),
              ),
            ))
              _pintasanLayanan('Cuci', 'cuci', Icons.water_drop_outlined),
            if (daftar.any(
              (laundry) => laundry.layanan.any(
                (layanan) => _layananCocok(layanan, 'setrika'),
              ),
            ))
              _pintasanLayanan('Setrika', 'setrika', Icons.iron_outlined),
          ],
        ),
      ],
      const SizedBox(height: 16),
      if (_repository.modeDemo)
        _judulBagian('Katalog Layanan', 'Data demo')
      else
        Text('Katalog Layanan', style: AppFonts.heading(size: 17)),
      const SizedBox(height: 8),
      if (katalog.connectionState == ConnectionState.waiting)
        const Center(child: CircularProgressIndicator())
      else if (katalog.hasError)
        Column(
          children: [
            const Text('Katalog gagal dimuat.'),
            TextButton(
              onPressed: () {
                setState(() => _katalog = _repository.ambilKatalog());
              },
              child: const Text('Coba lagi'),
            ),
          ],
        )
      else if (hasil.isEmpty)
        Text(
          searchC.text.trim().isEmpty
              ? 'Belum ada laundry tersedia.'
              : 'Hasil pencarian tidak ditemukan.',
        )
      else
        for (final laundry in hasil) ...[
          if (daftar.length > 1)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(laundry.nama, style: AppFonts.heading(size: 16)),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _bukaDetail(laundry),
            ),
          if (laundry.layanan.isEmpty)
            const Text('Belum ada layanan tersedia.'),
          for (final layanan in laundry.layanan)
            if (_mitraCocok(laundry, kataKunci) ||
                _layananCocok(layanan, kataKunci))
              _barisLayanan(laundry, layanan),
        ],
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
          ? ListView(padding: padding, children: _buildMerchantHome())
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
