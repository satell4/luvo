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
    final user = AuthController.instance.currentUser;
    final name = user?.name.isNotEmpty == true ? user!.name : 'Pengguna';
    final email = user?.email.isNotEmpty == true ? user!.email : '-';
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
                    isMerchant ? Icons.storefront_rounded : Icons.person_rounded,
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
                        style: AppFonts.heading(size: 18, color: AppColors.putih),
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
          const SizedBox(height: 20),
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
  }
}
