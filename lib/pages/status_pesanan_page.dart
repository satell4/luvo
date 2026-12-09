import 'package:flutter/material.dart';
import '../controllers/auth_controller.dart';
import '../controllers/pesanan_controller.dart';
import '../models/pesanan.dart';
import '../theme/app_colors.dart';
import '../theme/app_fonts.dart';

class StatusPesananPage extends StatefulWidget {
  final int? pesananId;

  const StatusPesananPage({super.key, this.pesananId});

  @override
  State<StatusPesananPage> createState() => _StatusPesananPageState();
}

class _StatusPesananPageState extends State<StatusPesananPage> {
  final controller = PesananController.instance;

  int? selectedPesananId;
  bool memuatDetail = true;
  int nomorPermintaan = 0;

  bool get isMerchant =>
      AuthController.instance.currentUser?.role == 'merchant';

  @override
  void initState() {
    super.initState();
    selectedPesananId = widget.pesananId;
    _muatData();
  }

  Future<void> _muatData() async {
    final nomor = ++nomorPermintaan;

    if (mounted) {
      setState(() => memuatDetail = true);
    }

    await controller.muatDaftarPesanan();

    if (!mounted || nomor != nomorPermintaan) return;

    final daftar = controller.daftarPesanan;

    if (daftar.isEmpty) {
      setState(() {
        selectedPesananId = null;
        memuatDetail = false;
      });
      return;
    }

    final tersedia = daftar.any((item) => item.id == selectedPesananId);

    final id = tersedia ? selectedPesananId : daftar.first.id;

    setState(() {
      selectedPesananId = id;
    });

    if (id != null) {
      await controller.muatDetailPesanan(id);
    }

    if (!mounted || nomor != nomorPermintaan) return;

    setState(() => memuatDetail = false);
  }

  Future<void> _pilihPesanan(int id) async {
    if (id == selectedPesananId) return;

    final nomor = ++nomorPermintaan;

    setState(() {
      selectedPesananId = id;
      memuatDetail = true;
    });

    await controller.muatDetailPesanan(id);

    if (!mounted || nomor != nomorPermintaan) return;

    setState(() => memuatDetail = false);
  }

  Pesanan? get pesananTerpilih {
    final aktif = controller.pesananAktif;

    if (aktif?.id == selectedPesananId) {
      return aktif;
    }

    for (final item in controller.daftarPesanan) {
      if (item.id == selectedPesananId) {
        return item;
      }
    }

    return null;
  }

  List<StatusPesanan> _statusSelanjutnya(StatusPesanan status) {
    switch (status) {
      case StatusPesanan.menungguKonfirmasi:
        return [StatusPesanan.diterima, StatusPesanan.ditolak];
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

  int _langkahStatus(StatusPesanan status) {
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

  String _judulStatus(StatusPesanan status) {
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

  String _deskripsiStatus(StatusPesanan status) {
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

  Color _warnaStatus(StatusPesanan status) {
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

  String _formatTanggal(String tanggal) {
    final hasil = DateTime.tryParse(tanggal);

    if (hasil == null) return tanggal;

    final hari = hasil.day.toString().padLeft(2, '0');
    final bulan = hasil.month.toString().padLeft(2, '0');

    return '$hari/$bulan/${hasil.year}';
  }

  String _waktu(DateTime tanggal) {
    final lokal = tanggal.toLocal();

    final hari = lokal.day.toString().padLeft(2, '0');
    final bulan = lokal.month.toString().padLeft(2, '0');
    final jam = lokal.hour.toString().padLeft(2, '0');
    final menit = lokal.minute.toString().padLeft(2, '0');

    return '$hari/$bulan/${lokal.year} · $jam:$menit';
  }

  String _formatBerat(double berat) {
    return berat % 1 == 0 ? berat.toStringAsFixed(0) : berat.toStringAsFixed(1);
  }

  Future<void> _perbaruiStatus(Pesanan pesanan) async {
    if (pesanan.id == null || !isMerchant) return;

    final pilihan = _statusSelanjutnya(pesanan.status);

    if (pilihan.isEmpty) return;

    final statusBaru = await showModalBottomSheet<StatusPesanan>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Perbarui Status Pesanan',
                  style: AppFonts.heading(size: 18),
                ),
                const SizedBox(height: 12),
                ...pilihan.map(
                  (status) => ListTile(
                    leading: Icon(
                      status == StatusPesanan.ditolak
                          ? Icons.cancel_outlined
                          : Icons.check_circle_outline,
                      color: status == StatusPesanan.ditolak
                          ? AppColors.merah
                          : AppColors.primary,
                    ),
                    title: Text(teksStatus(status)),
                    onTap: () => Navigator.pop(context, status),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (statusBaru == null || !mounted) return;

    String alasan = '';

    if (statusBaru == StatusPesanan.ditolak) {
      final alasanController = TextEditingController();

      final hasilAlasan = await showDialog<String>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Alasan Penolakan'),
            content: TextField(
              controller: alasanController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Masukkan alasan penolakan',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, alasanController.text.trim());
                },
                child: const Text('Tolak Pesanan'),
              ),
            ],
          );
        },
      );

      alasanController.dispose();

      if (hasilAlasan == null || !mounted) return;

      if (hasilAlasan.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Alasan penolakan wajib diisi'),
            backgroundColor: AppColors.merah,
          ),
        );
        return;
      }

      alasan = hasilAlasan;
    }

    final berhasil = await controller.ubahStatus(
      pesanan.id!,
      statusBaru,
      alasanTolak: alasan,
      keterangan: 'Status diperbarui oleh mitra',
    );

    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);

    if (berhasil) {
      messenger
        ..hideCurrentSnackBar()
        ..showMaterialBanner(
          MaterialBanner(
            backgroundColor: AppColors.accent,
            leading: const Icon(
              Icons.check_circle_rounded,
              color: Colors.white,
            ),
            content: const Text(
              'Status berhasil diperbarui',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            actions: [
              TextButton(
                onPressed: messenger.hideCurrentMaterialBanner,
                child: const Text(
                  'Tutup',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        );

      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          messenger.hideCurrentMaterialBanner();
        }
      });
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(controller.pesanError ?? 'Gagal memperbarui status'),
          backgroundColor: AppColors.merah,
        ),
      );
    }
  }

  Widget _petaTracking() {
    return SizedBox(
      height: 265,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: [
              Positioned.fill(child: CustomPaint(painter: _PetaJalanPainter())),
              Positioned(
                top: 14,
                left: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.map_outlined,
                        size: 15,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Peta Lokasi',
                        style: AppFonts.body(size: 11, weight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: constraints.maxWidth * 0.17,
                top: constraints.maxHeight * 0.25,
                child: _marker(
                  Icons.person_pin_circle_rounded,
                  AppColors.primary,
                  'Lokasi Kamu',
                ),
              ),
              Positioned(
                right: constraints.maxWidth * 0.13,
                top: constraints.maxHeight * 0.61,
                child: _marker(
                  Icons.local_laundry_service_rounded,
                  AppColors.accent,
                  'Laundry',
                ),
              ),
              Positioned(
                bottom: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Peta sementara',
                    style: AppFonts.body(size: 10, color: AppColors.teksAbu),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _marker(IconData ikon, Color warna, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 39,
          height: 39,
          decoration: BoxDecoration(
            color: warna,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.16),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Icon(ikon, color: Colors.white, size: 21),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            style: AppFonts.body(size: 9, weight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  Widget _pilihanPesanan() {
    final daftar = controller.daftarPesanan
        .where((item) => item.id != null)
        .toList();

    if (daftar.length <= 1) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.putih,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          isExpanded: true,
          value: daftar.any((item) => item.id == selectedPesananId)
              ? selectedPesananId
              : null,
          hint: const Text('Pilih Pesanan'),
          items: daftar.map((item) {
            return DropdownMenuItem<int>(
              value: item.id!,
              child: Text(
                'Pesanan #${item.id} · ${item.layanan.nama}',
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: (id) {
            if (id != null) _pilihPesanan(id);
          },
        ),
      ),
    );
  }

  Widget _kartuTracking(Pesanan pesanan) {
    final status = pesanan.status;
    final warna = _warnaStatus(status);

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
                  _judulStatus(status),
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
                  'Estimasi selesai ${_formatTanggal(pesanan.estimasiSelesai)}',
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
              _deskripsiStatus(status),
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
            _deskripsiStatus(status),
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
                      style: AppFonts.body(size: 11, color: AppColors.teksAbu),
                    ),
                    Text(
                      '${_formatBerat(pesanan.beratKg)} kg',
                      style: AppFonts.body(size: 11, color: AppColors.teksAbu),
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
                  _formatTanggal(pesanan.tanggalJemput.toIso8601String()),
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
          if (isMerchant && _statusSelanjutnya(status).isNotEmpty) ...[
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: controller.sedangMemperbarui
                    ? null
                    : () => _perbaruiStatus(pesanan),
                icon: controller.sedangMemperbarui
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
                  controller.sedangMemperbarui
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

  Widget _progresPesanan(StatusPesanan status) {
    final langkah = _langkahStatus(status);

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
          color: _warnaStatus(status),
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
              color: langkah > tahapKiri ? AppColors.primary : AppColors.border,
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
                  child: const Icon(Icons.check, size: 14, color: Colors.white),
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
                      _waktu(item.dibuatPada),
                      style: AppFonts.body(size: 10, color: AppColors.teksAbu),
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

  Widget _tampilanKosong() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 100),
        const Icon(
          Icons.local_laundry_service_outlined,
          size: 58,
          color: AppColors.teksAbu,
        ),
        const SizedBox(height: 14),
        Text(
          'Belum ada pesanan',
          textAlign: TextAlign.center,
          style: AppFonts.heading(size: 17),
        ),
        const SizedBox(height: 6),
        Text(
          isMerchant
              ? 'Pesanan pelanggan akan muncul di sini.'
              : 'Pesanan yang kamu buat akan muncul di sini.',
          textAlign: TextAlign.center,
          style: AppFonts.body(size: 12, color: AppColors.teksAbu),
        ),
      ],
    );
  }

  Widget _tampilanError(String pesan) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 100),
        const Icon(
          Icons.cloud_off_outlined,
          size: 50,
          color: AppColors.teksAbu,
        ),
        const SizedBox(height: 14),
        Text(
          pesan,
          textAlign: TextAlign.center,
          style: AppFonts.body(color: AppColors.teksAbu),
        ),
        const SizedBox(height: 12),
        Center(
          child: ElevatedButton(
            onPressed: _muatData,
            child: const Text('Coba Lagi'),
          ),
        ),
      ],
    );
  }

  Widget _tampilanUtama(Pesanan pesanan) {
    return Column(
      children: [
        _petaTracking(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _muatData,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              children: [
                Container(
                  color: AppColors.putih,
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (controller.daftarPesanan.length > 1) ...[
                        Text(
                          'Pilih Pesanan',
                          style: AppFonts.heading(size: 15),
                        ),
                        const SizedBox(height: 10),
                        _pilihanPesanan(),
                        const SizedBox(height: 20),
                      ],
                      _kartuTracking(pesanan),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isMerchant ? 'Status Pesanan Mitra' : 'Status Pesanan'),
      ),
      body: AnimatedBuilder(
        animation: controller,
        builder: (context, child) {
          final pesanan = pesananTerpilih;

          if (memuatDetail) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.pesanError != null &&
              controller.daftarPesanan.isEmpty) {
            return _tampilanError(controller.pesanError!);
          }

          if (controller.daftarPesanan.isEmpty) {
            return RefreshIndicator(
              onRefresh: _muatData,
              child: _tampilanKosong(),
            );
          }

          if (pesanan == null) {
            return RefreshIndicator(
              onRefresh: _muatData,
              child: _tampilanKosong(),
            );
          }

          return _tampilanUtama(pesanan);
        },
      ),
    );
  }
}

class _PetaJalanPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final lebar = size.width;
    final tinggi = size.height;

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFF1F0E8),
    );

    final jalan = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..strokeWidth = 10
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final garisJalan = Paint()
      ..color = const Color(0xFFD8DCE0)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    final jalanKecil = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final jalur = [
      Path()
        ..moveTo(lebar * 0.12, 0)
        ..cubicTo(
          lebar * 0.22,
          tinggi * 0.25,
          lebar * 0.08,
          tinggi * 0.58,
          lebar * 0.20,
          tinggi,
        ),
      Path()
        ..moveTo(lebar * 0.50, 0)
        ..cubicTo(
          lebar * 0.44,
          tinggi * 0.30,
          lebar * 0.64,
          tinggi * 0.65,
          lebar * 0.53,
          tinggi,
        ),
      Path()
        ..moveTo(lebar * 0.85, 0)
        ..cubicTo(
          lebar * 0.78,
          tinggi * 0.30,
          lebar * 0.95,
          tinggi * 0.65,
          lebar * 0.83,
          tinggi,
        ),
      Path()
        ..moveTo(0, tinggi * 0.25)
        ..cubicTo(
          lebar * 0.30,
          tinggi * 0.15,
          lebar * 0.68,
          tinggi * 0.35,
          lebar,
          tinggi * 0.24,
        ),
      Path()
        ..moveTo(0, tinggi * 0.76)
        ..cubicTo(
          lebar * 0.30,
          tinggi * 0.62,
          lebar * 0.72,
          tinggi * 0.87,
          lebar,
          tinggi * 0.70,
        ),
      Path()
        ..moveTo(0, tinggi * 0.48)
        ..lineTo(lebar, tinggi * 0.45),
    ];

    for (final path in jalur) {
      canvas.drawPath(path, jalan);
      canvas.drawPath(path, garisJalan);
    }

    final jalanTambahan = [
      Path()
        ..moveTo(lebar * 0.30, 0)
        ..lineTo(lebar * 0.28, tinggi * 0.45)
        ..lineTo(lebar * 0.40, tinggi),
      Path()
        ..moveTo(lebar * 0.70, 0)
        ..lineTo(lebar * 0.68, tinggi * 0.40)
        ..lineTo(lebar * 0.76, tinggi),
      Path()
        ..moveTo(0, tinggi * 0.34)
        ..lineTo(lebar * 0.36, tinggi * 0.31)
        ..lineTo(lebar * 0.62, tinggi * 0.38)
        ..lineTo(lebar, tinggi * 0.32),
      Path()
        ..moveTo(0, tinggi * 0.62)
        ..lineTo(lebar * 0.36, tinggi * 0.57)
        ..lineTo(lebar * 0.65, tinggi * 0.66)
        ..lineTo(lebar, tinggi * 0.58),
    ];

    for (final path in jalanTambahan) {
      canvas.drawPath(path, jalanKecil);
      canvas.drawPath(path, garisJalan);
    }

    final sungai = Path()
      ..moveTo(-10, tinggi * 0.08)
      ..cubicTo(
        lebar * 0.28,
        tinggi * 0.18,
        lebar * 0.38,
        tinggi * 0.04,
        lebar * 0.58,
        tinggi * 0.18,
      )
      ..cubicTo(
        lebar * 0.76,
        tinggi * 0.30,
        lebar * 0.84,
        tinggi * 0.10,
        lebar + 10,
        tinggi * 0.20,
      );

    canvas.drawPath(
      sungai,
      Paint()
        ..color = const Color(0xFFB9E1E9)
        ..strokeWidth = 13
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    final rutePutus = Path()
      ..moveTo(lebar * 0.24, tinggi * 0.30)
      ..lineTo(lebar * 0.43, tinggi * 0.30)
      ..lineTo(lebar * 0.43, tinggi * 0.46)
      ..lineTo(lebar * 0.62, tinggi * 0.46);

    final ruteLanjut = Path()
      ..moveTo(lebar * 0.62, tinggi * 0.46)
      ..lineTo(lebar * 0.62, tinggi * 0.70)
      ..lineTo(lebar * 0.76, tinggi * 0.70);

    final warnaRute = Paint()
      ..color = const Color(0xFF3159B8)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (final metric in rutePutus.computeMetrics()) {
      var posisi = 0.0;

      while (posisi < metric.length) {
        final akhir = (posisi + 7).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(posisi, akhir), warnaRute);
        posisi += 12;
      }
    }

    canvas.drawPath(ruteLanjut, warnaRute);
  }

  @override
  bool shouldRepaint(covariant _PetaJalanPainter oldDelegate) {
    return false;
  }
}
