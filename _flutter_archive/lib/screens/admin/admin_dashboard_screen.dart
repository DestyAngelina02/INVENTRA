import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../models/loan_model.dart';
import '../../models/department_model.dart';
import '../../services/app_state_provider.dart';
import '../../widgets/metric_card.dart';
import '../../widgets/status_badge.dart';
import 'admin_users_screen.dart';
import 'admin_verification_screen.dart';
import 'admin_loans_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppStateProvider>(context);
    final users = appState.users;
    final items = appState.items;
    final loans = appState.loans;
    final pendingLoans = loans.where((l) => l.status == LoanStatus.menungguPersetujuan).length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.admin_panel_settings, color: AppColors.primaryNavy),
            SizedBox(width: 8),
            Text('Dashboard Administrator'),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Admin Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primaryNavy,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                children: [
                  Icon(Icons.security_outlined, size: 36, color: AppColors.accentGold),
                  SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pusat Kendali Sistem INVENTRA',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Monitoring seluruh pengguna, transaksi, dan aset inventaris Politeknik Negeri Lampung.',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textOnNavyMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Metrics Grid (4 Main Counters required by prompt)
            const Text(
              'Statistik Sistem Kampus',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: MetricCard(
                    title: 'Total Pengguna',
                    value: '${users.length}',
                    icon: Icons.people_outline,
                    iconColor: AppColors.primaryBlue,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const AdminUsersScreen()),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: MetricCard(
                    title: 'Total Inventaris',
                    value: '${appState.totalItemsCount}',
                    icon: Icons.inventory_2_outlined,
                    iconColor: AppColors.primaryNavy,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const AdminVerificationScreen()),
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: MetricCard(
                    title: 'Total Peminjaman',
                    value: '${loans.length}',
                    icon: Icons.assignment_outlined,
                    iconColor: AppColors.success,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: MetricCard(
                    title: 'Menunggu Review',
                    value: '$pendingLoans',
                    icon: Icons.pending_actions_outlined,
                    iconColor: AppColors.warning,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Management Action Buttons
            const Text(
              'Menu Pengelolaan Admin',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 12),

            _buildAdminMenuTile(
              icon: Icons.manage_accounts_outlined,
              iconColor: AppColors.primaryBlue,
              title: 'Kelola Data Pengguna',
              subtitle: '${users.length} akun terdaftar (Mahasiswa, UKM, Staff)',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AdminUsersScreen()),
                );
              },
            ),
            const SizedBox(height: 10),

            _buildAdminMenuTile(
              icon: Icons.verified_outlined,
              iconColor: AppColors.success,
              title: 'Verifikasi & Validasi Inventaris',
              subtitle: '${items.length} unit aset terdaftar dari seluruh jurusan & UKM',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AdminVerificationScreen()),
                );
              },
            ),
            const SizedBox(height: 10),

            _buildAdminMenuTile(
              icon: Icons.category_outlined,
              iconColor: AppColors.accentGold,
              title: 'Kelola Kategori Inventaris',
              subtitle: '${PolinelaUnitData.inventoryCategories.length - 1} Kategori aktif',
              onTap: () {
                _showCategoriesDialog(context);
              },
            ),
            const SizedBox(height: 10),

            _buildAdminMenuTile(
              icon: Icons.account_balance_outlined,
              iconColor: AppColors.primaryNavy,
              title: 'Kelola Jurusan & Program Studi',
              subtitle: '${PolinelaUnitData.allJurusan.length} Jurusan Polinela terdaftar',
              onTap: () {
                _showDepartmentsDialog(context);
              },
            ),
            const SizedBox(height: 10),

            _buildAdminMenuTile(
              icon: Icons.receipt_long_outlined,
              iconColor: AppColors.info,
              title: 'Kelola Transaksi Peminjaman',
              subtitle: '${loans.length} transaksi tercatat di sistem',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AdminLoansScreen()),
                );
              },
            ),
            const SizedBox(height: 24),

            // Recent Campus-Wide Activities
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Aktivitas Peminjaman Kampus Terkini',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                ),
                Text(
                  '${loans.length} transaksi',
                  style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              ],
            ),
            const SizedBox(height: 10),

            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: loans.take(5).length,
              itemBuilder: (context, index) {
                final loan = loans[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlueLight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.sync_alt, size: 16, color: AppColors.primaryNavy),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              loan.itemName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                            ),
                            Text(
                              '${loan.borrowerName} (${loan.borrowerUnit}) ➔ ${loan.itemOwnerName}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      StatusBadge.forLoan(loan.status),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminMenuTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.borderLight),
      ),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: iconColor, size: 22),
        ),
        title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
        trailing: const Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted),
      ),
    );
  }

  void _showCategoriesDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Kategori Inventaris Terdaftar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: PolinelaUnitData.inventoryCategories.length,
            separatorBuilder: (c, i) => const Divider(height: 1),
            itemBuilder: (c, i) {
              final cat = PolinelaUnitData.inventoryCategories[i];
              return ListTile(
                dense: true,
                leading: const Icon(Icons.label_outline, size: 18, color: AppColors.primaryNavy),
                title: Text(cat, style: const TextStyle(fontSize: 13)),
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup')),
        ],
      ),
    );
  }

  void _showDepartmentsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Jurusan & Unit Kampus Polinela', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: PolinelaUnitData.allJurusan.length,
            separatorBuilder: (c, i) => const Divider(height: 1),
            itemBuilder: (c, i) {
              final dept = PolinelaUnitData.allJurusan[i];
              final prodis = PolinelaUnitData.prodiByJurusan[dept] ?? [];
              return ExpansionTile(
                dense: true,
                title: Text(dept, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                children: prodis.map((p) => ListTile(
                  dense: true,
                  leading: const Icon(Icons.arrow_right, size: 16),
                  title: Text(p, style: const TextStyle(fontSize: 12)),
                )).toList(),
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup')),
        ],
      ),
    );
  }
}
