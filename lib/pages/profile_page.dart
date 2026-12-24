import 'package:flutter/material.dart';
import '../controllers/auth_controller.dart';
import '../theme/app_colors.dart';
import '../theme/app_fonts.dart';
import 'login_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  void _logout(BuildContext context) {
    AuthController.instance.logout();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  String _formatTampilanJam(String jamStr) {
    if (jamStr.isEmpty) return '16.00 WIB';
    final parts = jamStr.split(':');
    if (parts.length >= 2) {
      final h = parts[0].padLeft(2, '0');
      final m = parts[1].padLeft(2, '0');
      return '$h.$m WIB';
    }
    return '$jamStr WIB';
  }

  Future<void> _ubahJamAntarDefault(BuildContext context, String currentJam) async {
    final parts = currentJam.split(':');
    final initialHour = parts.isNotEmpty ? (int.tryParse(parts[0]) ?? 16) : 16;
    final initialMinute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;

    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initialHour, minute: initialMinute),
      helpText: 'PILIH JAM PENGANTARAN DEFAULT',
      confirmText: 'SIMPAN',
      cancelText: 'BATAL',
    );

    if (picked != null) {
      final hourStr = picked.hour.toString().padLeft(2, '0');
      final minuteStr = picked.minute.toString().padLeft(2, '0');
      final formatted = '$hourStr:$minuteStr';

      final error = await AuthController.instance.updateJamAntarDefault(formatted);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            content: error == null ? Row(
              children: [
                const Icon(Icons.check_circle_outline, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Jam pengantaran default berhasil disimpan: Pukul $hourStr.$minuteStr WIB',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ) : Text(error),
          ),
        );
      }
    }
  }

  Future<void> _ubahLokasi(BuildContext context) async {
    final user = AuthController.instance.currentUser;
    if (user == null) return;
    final noHp = TextEditingController(text: user.noHp);
    final alamat = TextEditingController(text: user.alamat);
    final lokasi = TextEditingController(text: user.lokasi);
    final pin = TextEditingController(text: user.pinLokasiMaps);
    final simpan = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Ubah lokasi'),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: noHp, decoration: const InputDecoration(labelText: 'Nomor HP')),
          TextField(controller: alamat, decoration: const InputDecoration(labelText: 'Alamat lengkap')),
          TextField(controller: lokasi, decoration: const InputDecoration(labelText: 'Wilayah / lokasi')),
          TextField(controller: pin, decoration: const InputDecoration(labelText: 'Pin Maps (lat, lon)')),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(dialog, true), child: const Text('Simpan')),
        ],
      ),
    );
    if (simpan == true) {
      final error = await AuthController.instance.updateProfil({
        'noHp': noHp.text.trim(),
        'alamat': alamat.text.trim(), 'lokasi': lokasi.text.trim(),
        'pinLokasiMaps': pin.text.trim(),
      });
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error ?? 'Lokasi tersimpan di server')),
        );
      }
    }
    noHp.dispose(); alamat.dispose(); lokasi.dispose(); pin.dispose();
  }

  Widget _barisInfo(IconData ikon, String label, String isi) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primarySoft,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(ikon, color: AppColors.primary, size: 20),
      ),
      title: Text(
        label,
        style: AppFonts.body(color: AppColors.teksAbu, size: 12),
      ),
      subtitle: Text(
        isi,
        style: AppFonts.body(size: 15, weight: FontWeight.w600),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AuthController.instance,
      builder: (context, _) {
        final user = AuthController.instance.currentUser;
        final name = user?.name.isNotEmpty == true ? user!.name : 'Pengguna';
        final email = user?.email.isNotEmpty == true ? user!.email : '-';
        final noHp = user?.noHp?.isNotEmpty == true ? user!.noHp! : '-';
        final provinsi = user?.provinsi?.isNotEmpty == true ? user!.provinsi! : null;
        final kota = user?.kota?.isNotEmpty == true ? user!.kota! : null;
        final kecamatan = user?.kecamatan?.isNotEmpty == true ? user!.kecamatan! : null;
        final desa = user?.desa?.isNotEmpty == true ? user!.desa! : null;
        final lokasi = user?.lokasi?.isNotEmpty == true ? user!.lokasi! : '-';
        final alamat = user?.alamat?.isNotEmpty == true ? user!.alamat! : '-';
        final pinMaps = user?.pinLokasiMaps?.isNotEmpty == true ? user!.pinLokasiMaps! : '-';
        final jamAntar = user?.jamAntarDefault.isNotEmpty == true
            ? user!.jamAntarDefault
            : '16:00';
        final role = user?.role ?? 'user';
        final isMerchant = role.toLowerCase() == 'merchant';
        final roleText = isMerchant ? 'Merchant' : 'User';

        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            title: const Text('Akun'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            children: [
              // Kartu Header Profil
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppColors.gradien,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 34,
                      backgroundColor: AppColors.putih,
                      child: Icon(
                        isMerchant
                            ? Icons.storefront_rounded
                            : Icons.person_rounded,
                        size: 36,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: AppFonts.heading(
                              size: 18,
                              color: AppColors.putih,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            email,
                            style: AppFonts.body(
                              size: 13,
                              color: AppColors.putih.withValues(alpha: 0.85),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.accent,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              roleText,
                              style: AppFonts.body(
                                size: 11,
                                weight: FontWeight.w700,
                                color: AppColors.putih,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // CARD BARU: Preferensi Jam Pengantaran Default
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.putih,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.schedule_rounded,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Jam Pengantaran Default',
                                style: AppFonts.heading(size: 14),
                              ),
                              Text(
                                'Preferensi waktu pengantaran cucian',
                                style: AppFonts.body(
                                  size: 11,
                                  color: AppColors.teksAbu,
                                ),
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _ubahJamAntarDefault(context, jamAntar),
                          icon: const Icon(Icons.edit_outlined, size: 14),
                          label: const Text('Ubah'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primary),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            minimumSize: const Size(0, 32),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9FAFB),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.access_time_filled,
                                  size: 14,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _formatTampilanJam(jamAntar),
                                  style: AppFonts.heading(
                                    size: 13,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Otomatis terisi saat membuat pesanan baru (tetap dapat diubah per pesanan).',
                              style: AppFonts.body(
                                size: 11,
                                color: AppColors.teksAbu,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Rincian Akun & Alamat
              Container(
                decoration: BoxDecoration(
                  color: AppColors.putih,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _barisInfo(Icons.badge_outlined, 'Nama', name),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    _barisInfo(Icons.email_outlined, 'Email', email),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    _barisInfo(Icons.phone_outlined, 'Nomor HP', noHp),
                    if (provinsi != null) ...[
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      _barisInfo(Icons.map_outlined, 'Provinsi', provinsi),
                    ],
                    if (kota != null) ...[
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      _barisInfo(Icons.location_city_outlined, 'Kota / Kabupaten', kota),
                    ],
                    if (kecamatan != null) ...[
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      _barisInfo(Icons.holiday_village_outlined, 'Kecamatan', kecamatan),
                    ],
                    if (desa != null) ...[
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      _barisInfo(Icons.house_outlined, 'Desa / Kelurahan', desa),
                    ],
                    if (provinsi == null && kota == null) ...[
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      _barisInfo(Icons.location_city_outlined, 'Lokasi', lokasi),
                    ],
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    _barisInfo(Icons.home_outlined, 'Alamat Lengkap', alamat),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    _barisInfo(Icons.pin_drop_outlined, 'Pin Lokasi Maps', pinMaps),
                    TextButton.icon(
                      onPressed: () => _ubahLokasi(context),
                      icon: const Icon(Icons.edit_location_alt_outlined),
                      label: const Text('Ubah lokasi'),
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    _barisInfo(
                      isMerchant
                          ? Icons.storefront_outlined
                          : Icons.account_circle_outlined,
                      'Peran Akun',
                      roleText,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              OutlinedButton.icon(
                onPressed: () => _logout(context),
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Logout'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.merah,
                  side: const BorderSide(color: AppColors.merah),
                  minimumSize: const Size(double.infinity, 52),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
