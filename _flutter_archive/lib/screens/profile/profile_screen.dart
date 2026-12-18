import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../models/user_model.dart';
import '../../services/app_state_provider.dart';
import '../inventory/manage_inventory_screen.dart';
import '../loans/loan_history_screen.dart';
import '../admin/admin_dashboard_screen.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _showEditProfileDialog(BuildContext context, AppStateProvider appState, UserModel user) {
    final nameCtrl = TextEditingController(text: user.name);
    final phoneCtrl = TextEditingController(text: user.phone ?? '');
    final emailCtrl = TextEditingController(text: user.email);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Ubah Profil Saya', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nama Lengkap', prefixIcon: Icon(Icons.person_outline, size: 20)),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emailCtrl,
                decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email_outlined, size: 20)),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneCtrl,
                decoration: const InputDecoration(labelText: 'Nomor WhatsApp / HP', prefixIcon: Icon(Icons.phone_outlined, size: 20)),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              appState.updateCurrentUser(
                name: nameCtrl.text.trim(),
                email: emailCtrl.text.trim(),
                phone: phoneCtrl.text.trim(),
              );
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Profil berhasil diperbarui!'), backgroundColor: AppColors.success),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy),
            child: const Text('Simpan', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showRoleSwitcher(BuildContext context, AppStateProvider appState) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.swap_horiz, color: AppColors.primaryNavy),
                  SizedBox(width: 8),
                  Text(
                    'Pindah Peran / Akun Demo Polinela',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.primaryNavy),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'Uji coba alur peminjaman dari perspektif Mahasiswa TRI (Peminjam), Mahasiswa MI (Pemilik Proyektor), UKM, atau Admin:',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              ...appState.users.map((u) {
                final isSelected = appState.currentUser?.id == u.id;
                return ListTile(
                  dense: true,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  tileColor: isSelected ? AppColors.primaryBlueLight : null,
                  leading: CircleAvatar(
                    backgroundColor: isSelected ? AppColors.primaryNavy : AppColors.surfaceMuted,
                    child: Text(
                      u.name[0],
                      style: TextStyle(
                        color: isSelected ? Colors.white : AppColors.primaryNavy,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(u.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  subtitle: Text('${u.unitName} • ${u.role.displayName}', style: const TextStyle(fontSize: 11.5)),
                  trailing: isSelected
                      ? const Icon(Icons.check_circle, color: AppColors.primaryNavy, size: 20)
                      : null,
                  onTap: () {
                    appState.switchUser(u.id);
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Beralih ke akun ${u.name} (${u.unitName})')),
                    );
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.info_outline, color: AppColors.primaryNavy),
            SizedBox(width: 8),
            Text('Tentang INVENTRA', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'INVENTRA (Aplikasi Peminjaman dan Berbagi Inventaris)',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 6),
            Text(
              'Aplikasi ini dirancang khusus untuk memfasilitasi peminjaman dan berbagi inventaris antar program studi, jurusan, dan Unit Kegiatan Mahasiswa (UKM) di lingkungan Politeknik Negeri Lampung secara digital, akurat, dan transparan.',
              style: TextStyle(fontSize: 12.5, height: 1.4, color: AppColors.textSecondary),
            ),
            SizedBox(height: 10),
            Text(
              'Dikembangkan dengan Flutter & Dart • Desain terinspirasi oleh ILAB Polinela.',
              style: TextStyle(fontSize: 11.5, color: AppColors.primaryNavyLight, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppStateProvider>(context);
    final user = appState.currentUser;
    final isAdmin = appState.isAdmin;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Profil Pengguna'),
        actions: [
          IconButton(
            icon: const Icon(Icons.swap_horiz, color: AppColors.primaryNavy),
            tooltip: 'Ganti Akun Demo',
            onPressed: () => _showRoleSwitcher(context, appState),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            // User Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: AppColors.primaryNavy,
                    child: Text(
                      user != null && user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                      style: const TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user?.name ?? 'Tamu INVENTRA',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${user?.identifier ?? "-"} • ${user?.email ?? "-"}',
                    style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlueLight,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${user?.unitName ?? ""} (${user?.role.displayName ?? ""})',
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.primaryNavy),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?.department ?? '',
                    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                  if (user != null) ...[
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () => _showEditProfileDialog(context, appState, user),
                      icon: const Icon(Icons.edit_outlined, size: 15),
                      label: const Text('Ubah Profil Saya', style: TextStyle(fontSize: 12)),
                      style: OutlinedButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        foregroundColor: AppColors.primaryNavy,
                        side: const BorderSide(color: AppColors.primaryNavy),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Quick Role Switcher Banner
            Material(
              color: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: AppColors.borderLight),
              ),
              child: ListTile(
                onTap: () => _showRoleSwitcher(context, appState),
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.accentGold.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.swap_horiz, color: Color(0xFFB45309), size: 20),
                ),
                title: const Text('Ganti Peran / Akun Demo', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
                subtitle: const Text('Beralih ke Mahasiswa MI, TRI, UKM, atau Admin', style: TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                trailing: const Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted),
              ),
            ),
            const SizedBox(height: 16),

            // Navigation list
            Material(
              color: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: AppColors.borderLight),
              ),
              child: Column(
                children: [
                  ListTile(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ManageInventoryScreen()),
                      );
                    },
                    leading: const Icon(Icons.inventory_2_outlined, color: AppColors.primaryNavy),
                    title: const Text('Kelola Inventaris Unit Saya', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                    subtitle: const Text('Tambah, ubah stok, dan kelola aset', style: TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                    trailing: const Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const LoanHistoryScreen()),
                      );
                    },
                    leading: const Icon(Icons.history_outlined, color: AppColors.primaryNavy),
                    title: const Text('Riwayat Pengajuan Peminjaman', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                    subtitle: const Text('Pantau status permohonan pinjam & tiket digital', style: TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                    trailing: const Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted),
                  ),
                  if (isAdmin) ...[
                    const Divider(height: 1),
                    ListTile(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const AdminDashboardScreen()),
                        );
                      },
                      leading: const Icon(Icons.admin_panel_settings_outlined, color: AppColors.accentGold),
                      title: const Text('Dashboard Administrator Kampus', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: Color(0xFFB45309))),
                      subtitle: const Text('Kelola seluruh pengguna & verifikasi barang', style: TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                      trailing: const Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted),
                    ),
                  ],
                  const Divider(height: 1),
                  ListTile(
                    onTap: () => _showAboutDialog(context),
                    leading: const Icon(Icons.info_outline, color: AppColors.primaryNavy),
                    title: const Text('Tentang INVENTRA Polinela', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                    trailing: const Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Logout or Login Switch
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginScreen()),
                  );
                },
                icon: const Icon(Icons.login, size: 18),
                label: const Text('Masuk dengan Akun Lain / Login'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryNavy,
                  side: const BorderSide(color: AppColors.borderMedium),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
