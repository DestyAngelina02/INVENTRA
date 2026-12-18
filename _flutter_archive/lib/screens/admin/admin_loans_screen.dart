import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../models/loan_model.dart';
import '../../services/app_state_provider.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/empty_state.dart';

class AdminLoansScreen extends StatefulWidget {
  const AdminLoansScreen({super.key});

  @override
  State<AdminLoansScreen> createState() => _AdminLoansScreenState();
}

class _AdminLoansScreenState extends State<AdminLoansScreen> {
  final _searchCtrl = TextEditingController();
  String _selectedStatus = 'Semua';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  String _statusLabel(LoanStatus s) {
    switch (s) {
      case LoanStatus.menungguPersetujuan:
        return 'Menunggu';
      case LoanStatus.disetujui:
        return 'Disetujui';
      case LoanStatus.ditolak:
        return 'Ditolak';
      case LoanStatus.sedangDipinjam:
        return 'Dipinjam';
      case LoanStatus.menungguKonfirmasiPengembalian:
        return 'Konfirmasi';
      case LoanStatus.selesai:
        return 'Selesai';
    }
  }

  void _confirmDelete(BuildContext context, AppStateProvider appState, LoanModel loan) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Transaksi?', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        content: Text(
          'Transaksi peminjaman "${loan.itemName}" oleh ${loan.borrowerName} akan dihapus dari sistem. Stok barang akan dipulihkan jika transaksi masih aktif.',
          style: const TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              appState.deleteLoan(loan.id);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Transaksi berhasil dihapus.'),
                  backgroundColor: AppColors.danger,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showLoanDetail(BuildContext context, LoanModel loan, AppStateProvider appState) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        minChildSize: 0.4,
        expand: false,
        builder: (ctx, scrollCtrl) => SingleChildScrollView(
          controller: scrollCtrl,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderLight,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Detail Transaksi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  StatusBadge.forLoan(loan.status),
                ],
              ),
              const SizedBox(height: 16),
              _detailRow('ID Transaksi', loan.id),
              _detailRow('Barang', loan.itemName),
              _detailRow('Pemilik Barang', loan.itemOwnerName),
              _detailRow('Peminjam', loan.borrowerName),
              _detailRow('ID Peminjam', loan.borrowerIdentifier),
              _detailRow('Unit Peminjam', loan.borrowerUnit),
              _detailRow('Jumlah', '${loan.quantity} unit'),
              _detailRow('Tanggal Pinjam', _formatDate(loan.startDate)),
              _detailRow('Tanggal Kembali', _formatDate(loan.endDate)),
              _detailRow('Keperluan', loan.purpose),
              if (loan.rejectionReason != null)
                _detailRow('Alasan Tolak', loan.rejectionReason!),
              if (loan.returnNotes != null)
                _detailRow('Catatan Pengembalian', loan.returnNotes!),
              const SizedBox(height: 20),

              // Admin Actions
              if (loan.status == LoanStatus.menungguPersetujuan) ...[
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          appState.rejectLoan(loan.id, 'Ditolak oleh Admin');
                          Navigator.pop(ctx);
                        },
                        icon: const Icon(Icons.close, size: 16),
                        label: const Text('Tolak'),
                        style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          appState.approveLoan(loan.id);
                          Navigator.pop(ctx);
                        },
                        icon: const Icon(Icons.check, size: 16),
                        label: const Text('Setujui'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.success,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
              ],

              if (loan.status == LoanStatus.menungguKonfirmasiPengembalian)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      appState.confirmReturn(loan.id);
                      Navigator.pop(ctx);
                    },
                    icon: const Icon(Icons.check_circle_outline, size: 16),
                    label: const Text('Konfirmasi Pengembalian'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryNavy,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _confirmDelete(context, appState, loan);
                  },
                  icon: const Icon(Icons.delete_outline, size: 16),
                  label: const Text('Hapus Transaksi Ini'),
                  style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted, fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12.5, color: AppColors.textPrimary, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppStateProvider>(context);
    final allLoans = appState.loans;
    final query = _searchCtrl.text.trim().toLowerCase();

    final filtered = allLoans.where((l) {
      final matchSearch = query.isEmpty ||
          l.itemName.toLowerCase().contains(query) ||
          l.borrowerName.toLowerCase().contains(query) ||
          l.borrowerUnit.toLowerCase().contains(query) ||
          l.itemOwnerName.toLowerCase().contains(query);
      final matchStatus = _selectedStatus == 'Semua' || _statusLabel(l.status) == _selectedStatus;
      return matchSearch && matchStatus;
    }).toList();

    final statusOptions = ['Semua', 'Menunggu', 'Disetujui', 'Ditolak', 'Dipinjam', 'Konfirmasi', 'Selesai'];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Kelola Transaksi Peminjaman'),
      ),
      body: Column(
        children: [
          // Search + Filter
          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.surface,
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Cari barang, peminjam, unit...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() {});
                            },
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 34,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: statusOptions.length,
                    separatorBuilder: (context, index) => const SizedBox(width: 6),
                    itemBuilder: (ctx, i) {
                      final s = statusOptions[i];
                      final isSel = _selectedStatus == s;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedStatus = s),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: isSel ? AppColors.primaryNavy : AppColors.background,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSel ? AppColors.primaryNavy : AppColors.borderLight,
                            ),
                          ),
                          child: Text(
                            s,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: isSel ? Colors.white : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${filtered.length} transaksi',
                  style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                ),
                Text(
                  'Total: ${allLoans.length}',
                  style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              ],
            ),
          ),

          Expanded(
            child: filtered.isEmpty
                ? const EmptyState(
                    icon: Icons.assignment_outlined,
                    title: 'Belum Ada Transaksi',
                    message: 'Tidak ada transaksi peminjaman yang sesuai filter.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filtered.length,
                    itemBuilder: (ctx, index) {
                      final loan = filtered[index];
                      return GestureDetector(
                        onTap: () => _showLoanDetail(context, loan, appState),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.borderLight),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      loan.itemName,
                                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  StatusBadge.forLoan(loan.status),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${loan.borrowerName} (${loan.borrowerUnit})',
                                style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                'Pemilik: ${loan.itemOwnerName} • ${loan.quantity} unit',
                                style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${_formatDate(loan.startDate)} – ${_formatDate(loan.endDate)}',
                                    style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                                  ),
                                  Row(
                                    children: [
                                      GestureDetector(
                                        onTap: () => _showLoanDetail(context, loan, appState),
                                        child: const Text(
                                          'Detail →',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.primaryBlue,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      GestureDetector(
                                        onTap: () => _confirmDelete(context, appState, loan),
                                        child: const Icon(Icons.delete_outline, size: 16, color: AppColors.danger),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

