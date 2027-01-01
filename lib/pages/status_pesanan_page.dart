import 'package:flutter/material.dart';

import '../controllers/auth_controller.dart';
import '../controllers/pesanan_controller.dart';
import '../models/pesanan.dart';
import '../theme/app_colors.dart';
import '../theme/app_fonts.dart';
import '../widgets/map_status_pesanan.dart';
import '../widgets/kartu_status_pesanan.dart';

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

    setState(() => selectedPesananId = id);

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

  Future<void> _perbaruiStatus(Pesanan pesanan) async {
    if (pesanan.id == null || !isMerchant) return;

    final pilihan = statusSelanjutnya(pesanan.status);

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
                    leading: const Icon(
                      Icons.check_circle_outline,
                      color: AppColors.primary,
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

    final berhasil = await controller.ubahStatus(
      pesanan.id!,
      statusBaru,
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
        StatusMapWidget(pesanan: pesanan),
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
                      StatusTrackingCard(
                        pesanan: pesanan,
                        controller: controller,
                        isMerchant: isMerchant,
                        sedangMemperbarui: controller.sedangMemperbarui,
                        onUpdateStatus: () => _perbaruiStatus(pesanan),
                      ),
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
      appBar: AppBar(title: const Text('Status Pesanan')),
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
