import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../constants/app_colors.dart';
import '../../models/loan_model.dart';
import '../../services/app_state_provider.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/empty_state.dart';

class IncomingLoansScreen extends StatefulWidget {
  const IncomingLoansScreen({super.key});

  @override
  State<IncomingLoansScreen> createState() => _IncomingLoansScreenState();
}

class _IncomingLoansScreenState extends State<IncomingLoansScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showRejectDialog(BuildContext context, AppStateProvider appState, LoanModel loan) {
    final reasonController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Tolak Pengajuan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tuliskan alasan penolakan untuk ${loan.borrowerName}:', style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 10),
            TextField(
              controller: reasonController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'misal: Barang sedang dalam perbaikan / jadwal bentrok dengan acara prodi',
                hintStyle: TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final reason = reasonController.text.trim().isEmpty
                  ? 'Permintaan tidak dapat disetujui saat ini.'
                  : reasonController.text.trim();
              appState.rejectLoan(loan.id, reason);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Pengajuan berhasil ditolak.')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Tolak Pengajuan', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showConfirmReturnDialog(BuildContext context, AppStateProvider appState, LoanModel loan) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.assignment_turned_in_outlined, color: AppColors.success, size: 24),
            SizedBox(width: 8),
            Text('Konfirmasi Pengembalian', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pastikan barang "${loan.itemName}" sebanyak ${loan.quantity} unit telah diperiksa kondisinya dan dikembalikan secara lengkap.',
              style: const TextStyle(fontSize: 13, height: 1.4),
            ),
            if (loan.returnNotes != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Catatan Peminjam: "${loan.returnNotes}"',
                  style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              appState.confirmReturn(loan.id);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Pengembalian dikonfirmasi! Stok barang telah dipulihkan.'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
            child: const Text('Konfirmasi Diterima', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppStateProvider>(context);
    final user = appState.currentUser;
    final allRequests = appState.incomingLoanRequests;

    // Split requests by tabs
    final pendingRequests = allRequests
        .where((l) => l.status == LoanStatus.menungguPersetujuan)
        .toList();

    final activeOrReturnRequests = allRequests
        .where((l) =>
            l.status == LoanStatus.disetujui ||
            l.status == LoanStatus.sedangDipinjam ||
            l.status == LoanStatus.menungguKonfirmasiPengembalian)
        .toList();

    final completedRequests = allRequests
        .where((l) => l.status == LoanStatus.selesai || l.status == LoanStatus.ditolak)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Manajemen Peminjaman'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primaryNavy,
          unselectedLabelColor: AppColors.textMuted,
          indicatorColor: AppColors.primaryNavy,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          tabs: [
            Tab(text: 'Menunggu (${pendingRequests.length})'),
            Tab(text: 'Aktif (${activeOrReturnRequests.length})'),
            Tab(text: 'Riwayat (${completedRequests.length})'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Unit Banner Context
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: AppColors.primaryBlueLight.withValues(alpha: 0.4),
            child: Row(
              children: [
                const Icon(Icons.verified_user_outlined, size: 16, color: AppColors.primaryNavy),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    user != null
                        ? 'Pengelolaan Inventaris Milik: ${user.unitName}'
                        : 'Pengelolaan Inventaris Polinela',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryNavy,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Tab views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildRequestList(context, appState, pendingRequests, isPendingTab: true),
                _buildRequestList(context, appState, activeOrReturnRequests),
                _buildRequestList(context, appState, completedRequests),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestList(
    BuildContext context,
    AppStateProvider appState,
    List<LoanModel> list, {
    bool isPendingTab = false,
  }) {
    if (list.isEmpty) {
      return const EmptyState(
        icon: Icons.inbox_outlined,
        title: 'Tidak Ada Permintaan',
        message: 'Belum ada data peminjaman inventaris pada kategori ini.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final loan = list[index];
        return _buildLoanManageCard(context, appState, loan);
      },
    );
  }

  Widget _buildLoanManageCard(BuildContext context, AppStateProvider appState, LoanModel loan) {
    final dateFormat = DateFormat('dd MMM yyyy');

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Item Name & Status
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loan.itemName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Jumlah: ${loan.quantity} unit • ${loan.itemCategory}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              StatusBadge.forLoan(loan.status),
            ],
          ),
          const Divider(height: 20),

          // Borrower Info Box
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.person, size: 15, color: AppColors.primaryNavy),
                    const SizedBox(width: 6),
                    Text(
                      '${loan.borrowerName} (${loan.borrowerIdentifier})',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryNavy,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Asal: ${loan.borrowerUnit} (${loan.borrowerDepartment})',
                  style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                ),
                Text(
                  'Kontak: ${loan.borrowerPhone}',
                  style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 6),
                Text(
                  'Keperluan: "${loan.purpose}"',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (loan.notes != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Catatan: ${loan.notes}',
                    style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Dates row
          Row(
            children: [
              const Icon(Icons.schedule, size: 14, color: AppColors.textMuted),
              const SizedBox(width: 6),
              Text(
                'Jadwal: ${dateFormat.format(loan.startDate)} s/d ${dateFormat.format(loan.endDate)}',
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Action Buttons Based on Status
          if (loan.status == LoanStatus.menungguPersetujuan) ...[
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _showRejectDialog(context, appState, loan),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger,
                      side: const BorderSide(color: AppColors.danger),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('Tolak Permintaan', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      appState.approveLoan(loan.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Peminjaman disetujui! Peminjam dapat mengambil barang sesuai jadwal.'),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('Setujui Pinjam', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ] else if (loan.status == LoanStatus.disetujui) ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  appState.markAsBorrowed(loan.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Status diubah: Barang telah diambil & sedang dipinjam.')),
                  );
                },
                icon: const Icon(Icons.handshake, size: 16, color: Colors.white),
                label: const Text('Tandai Barang Telah Diambil', style: TextStyle(fontSize: 12.5, color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryNavy,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
          ] else if (loan.status == LoanStatus.menungguKonfirmasiPengembalian) ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _showConfirmReturnDialog(context, appState, loan),
                icon: const Icon(Icons.check_circle_outline, size: 16, color: Colors.white),
                label: const Text('Periksa & Konfirmasi Pengembalian', style: TextStyle(fontSize: 12.5, color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
          ] else if (loan.status == LoanStatus.ditolak && loan.rejectionReason != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.dangerBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Alasan Penolakan: ${loan.rejectionReason}',
                style: const TextStyle(color: AppColors.danger, fontSize: 12),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
