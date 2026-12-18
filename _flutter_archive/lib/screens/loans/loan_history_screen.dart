import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../constants/app_colors.dart';
import '../../models/loan_model.dart';
import '../../services/app_state_provider.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/empty_state.dart';
import 'payment_screen.dart';

class LoanHistoryScreen extends StatefulWidget {
  const LoanHistoryScreen({super.key});

  @override
  State<LoanHistoryScreen> createState() => _LoanHistoryScreenState();
}

class _LoanHistoryScreenState extends State<LoanHistoryScreen> {
  String _selectedStatusFilter = 'Semua';

  void _confirmCancelLoan(BuildContext context, AppStateProvider appState, LoanModel loan) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Batalkan Pengajuan?', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        content: Text(
          'Apakah Anda yakin ingin membatalkan pengajuan peminjaman "${loan.itemName}"? Stok barang akan segera dipulihkan.',
          style: const TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Kembali'),
          ),
          ElevatedButton(
            onPressed: () {
              appState.deleteLoan(loan.id);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Pengajuan peminjaman berhasil dibatalkan.'),
                  backgroundColor: AppColors.danger,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Batalkan', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showReturnDialog(BuildContext context, AppStateProvider appState, LoanModel loan) {
    final notesController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Ajukan Pengembalian Barang', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Anda akan mengembalikan "${loan.itemName}" ke ${loan.itemOwnerName}.', style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 12),
            TextField(
              controller: notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Kondisi Saat Dikembalikan',
                hintText: 'misal: Lengkap, tidak ada kerusakan, kabel tergulung rapi',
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
              final notes = notesController.text.trim().isEmpty
                  ? 'Barang dikembalikan dalam kondisi baik dan lengkap.'
                  : notesController.text.trim();
              appState.requestReturn(loan.id, notes);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Pengajuan pengembalian dikirim! Menunggu konfirmasi pemilik barang.'),
                  backgroundColor: AppColors.info,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy),
            child: const Text('Kirim Pengembalian', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showTicketDialog(BuildContext context, LoanModel loan) {
    final dateFormat = DateFormat('dd MMMM yyyy', 'id_ID');

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Tiket Pengambilan Aset',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.primaryNavy),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: 10),

              // Mock QR Code Box
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.qr_code_2_rounded, size: 90, color: AppColors.primaryNavy),
                    Text(
                      loan.id.toUpperCase(),
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              Text(
                loan.itemName,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'Jumlah: ${loan.quantity} Unit • ${loan.itemOwnerName}',
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 12),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Peminjam: ${loan.borrowerName} (${loan.borrowerIdentifier})', style: const TextStyle(fontSize: 11.5)),
                    Text('Lokasi: ${loan.itemLocation}', style: const TextStyle(fontSize: 11.5)),
                    Text('Batas Pinjam: ${dateFormat.format(loan.endDate)}', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Tunjukkan tiket digital ini kepada petugas lab / pengurus UKM saat serah terima barang.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppStateProvider>(context);
    final myLoans = appState.myLoans;

    final filterOptions = [
      'Semua',
      'Menunggu',
      'Disetujui',
      'Sedang Dipinjam',
      'Konfirmasi Kembali',
      'Selesai',
      'Ditolak',
    ];

    final filteredList = myLoans.where((loan) {
      if (_selectedStatusFilter == 'Semua') return true;
      if (_selectedStatusFilter == 'Menunggu') return loan.status == LoanStatus.menungguPersetujuan;
      if (_selectedStatusFilter == 'Disetujui') return loan.status == LoanStatus.disetujui;
      if (_selectedStatusFilter == 'Sedang Dipinjam') return loan.status == LoanStatus.sedangDipinjam;
      if (_selectedStatusFilter == 'Konfirmasi Kembali') return loan.status == LoanStatus.menungguKonfirmasiPengembalian;
      if (_selectedStatusFilter == 'Selesai') return loan.status == LoanStatus.selesai;
      if (_selectedStatusFilter == 'Ditolak') return loan.status == LoanStatus.ditolak;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Riwayat Peminjaman'),
      ),
      body: Column(
        children: [
          // Filter Status Chips
          Container(
            height: 52,
            padding: const EdgeInsets.symmetric(vertical: 8),
            color: AppColors.surface,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: filterOptions.length,
              separatorBuilder: (context, i) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final opt = filterOptions[index];
                final isSelected = _selectedStatusFilter == opt;
                return ChoiceChip(
                  label: Text(opt),
                  selected: isSelected,
                  selectedColor: AppColors.primaryNavy,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                  onSelected: (selected) {
                    setState(() {
                      _selectedStatusFilter = opt;
                    });
                  },
                );
              },
            ),
          ),

          // Loans List
          Expanded(
            child: filteredList.isEmpty
                ? const EmptyState(
                    icon: Icons.history,
                    title: 'Tidak Ada Riwayat Peminjaman',
                    message: 'Anda belum memiliki riwayat pengajuan peminjaman pada filter ini.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredList.length,
                    itemBuilder: (context, index) {
                      final loan = filteredList[index];
                      return _buildHistoryCard(context, appState, loan);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(BuildContext context, AppStateProvider appState, LoanModel loan) {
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
          // Status and Date
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              StatusBadge.forLoan(loan.status),
              Text(
                dateFormat.format(loan.createdAt),
                style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Item Name & Qty
          Text(
            loan.itemName,
            style: const TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Jumlah: ${loan.quantity} unit • Pemilik: ${loan.itemOwnerName}',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryNavyLight,
            ),
          ),
          const SizedBox(height: 8),

          // Details
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 14, color: AppColors.textMuted),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'Lokasi: ${loan.itemLocation}',
                        style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined, size: 14, color: AppColors.textMuted),
                    const SizedBox(width: 4),
                    Text(
                      'Durasi: ${dateFormat.format(loan.startDate)} - ${dateFormat.format(loan.endDate)}',
                      style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Keperluan: "${loan.purpose}"',
                  style: const TextStyle(fontSize: 11.5, fontStyle: FontStyle.italic, color: AppColors.textPrimary),
                ),
              ],
            ),
          ),

          if (loan.rejectionReason != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.dangerBg,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                'Alasan Penolakan: ${loan.rejectionReason}',
                style: const TextStyle(fontSize: 11.5, color: AppColors.danger),
              ),
            ),
          ],

          // ── BIAYA & STATUS PEMBAYARAN ──────────────────────────────
          if (loan.totalCost > 0) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: loan.paymentStatus == PaymentStatus.sudahDibayar
                    ? const Color(0xFFDCFCE7)
                    : AppColors.warningBg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: loan.paymentStatus == PaymentStatus.sudahDibayar
                      ? AppColors.successBorder
                      : AppColors.warningBorder,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        loan.paymentStatus == PaymentStatus.sudahDibayar
                            ? Icons.check_circle
                            : Icons.payments_outlined,
                        size: 15,
                        color: loan.paymentStatus == PaymentStatus.sudahDibayar
                            ? AppColors.success
                            : AppColors.warning,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        loan.paymentStatus.label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: loan.paymentStatus == PaymentStatus.sudahDibayar
                              ? AppColors.success
                              : const Color(0xFF92400E),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0)
                        .format(loan.totalCost),
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.primaryNavy),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 12),

          // Actions
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // Batalkan pengajuan if masih menunggu persetujuan
              if (loan.status == LoanStatus.menungguPersetujuan) ...[
                OutlinedButton.icon(
                  onPressed: () => _confirmCancelLoan(context, appState, loan),
                  icon: const Icon(Icons.cancel_outlined, size: 15, color: AppColors.danger),
                  label: const Text('Batalkan Pengajuan', style: TextStyle(fontSize: 12, color: AppColors.danger)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(color: AppColors.dangerBorder),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
                const SizedBox(width: 8),
              ],

              // Bayar button jika ada biaya & belum dibayar
              if (loan.totalCost > 0 && loan.paymentStatus == PaymentStatus.menungguPembayaran) ...[
                ElevatedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (ctx) => PaymentScreen(loan: loan)),
                  ),
                  icon: const Icon(Icons.payment, size: 15, color: Colors.white),
                  label: const Text('Bayar', style: TextStyle(fontSize: 12, color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.warning,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
                const SizedBox(width: 8),
              ],

              // Lihat bukti bayar jika sudah dibayar
              if (loan.paymentStatus == PaymentStatus.sudahDibayar) ...[
                OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (ctx) => PaymentScreen(loan: loan)),
                  ),
                  icon: const Icon(Icons.receipt_long_outlined, size: 14),
                  label: const Text('Bukti Bayar', style: TextStyle(fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
                const SizedBox(width: 8),
              ],

              // Ticket / QR Button if Disetujui or Sedang Dipinjam
              if (loan.status == LoanStatus.disetujui || loan.status == LoanStatus.sedangDipinjam) ...[
                OutlinedButton.icon(
                  onPressed: () => _showTicketDialog(context, loan),
                  icon: const Icon(Icons.qr_code, size: 16),
                  label: const Text('Tiket Digital', style: TextStyle(fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
                const SizedBox(width: 8),
              ],

              // Return Button if Sedang Dipinjam
              if (loan.status == LoanStatus.sedangDipinjam) ...[
                ElevatedButton.icon(
                  onPressed: () => _showReturnDialog(context, appState, loan),
                  icon: const Icon(Icons.assignment_return_outlined, size: 16, color: Colors.white),
                  label: const Text('Ajukan Pengembalian', style: TextStyle(fontSize: 12, color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryNavy,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
