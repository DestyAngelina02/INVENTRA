import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../constants/app_colors.dart';
import '../../models/loan_model.dart';
import '../../services/app_state_provider.dart';

class PaymentScreen extends StatefulWidget {
  final LoanModel loan;
  const PaymentScreen({super.key, required this.loan});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _selectedMethod = 'Transfer Bank';
  bool _isProcessing = false;

  static const List<Map<String, dynamic>> _methods = [
    {'label': 'Transfer Bank', 'icon': Icons.account_balance_outlined, 'sub': 'BRI / BNI / Mandiri'},
    {'label': 'QRIS', 'icon': Icons.qr_code_2, 'sub': 'Bayar lewat dompet digital'},
    {'label': 'Tunai di Kasir', 'icon': Icons.payments_outlined, 'sub': 'Bayar langsung ke petugas'},
    {'label': 'GoPay / OVO / Dana', 'icon': Icons.smartphone_outlined, 'sub': 'E-Wallet terdaftar'},
  ];

  String _formatCurrency(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }

  int get _durationDays {
    return widget.loan.endDate.difference(widget.loan.startDate).inDays.clamp(1, 365);
  }

  Future<void> _processPayment() async {
    setState(() => _isProcessing = true);
    await Future.delayed(const Duration(milliseconds: 1200));

    if (!mounted) return;
    final appState = Provider.of<AppStateProvider>(context, listen: false);
    appState.processPayment(widget.loan.id, _selectedMethod);

    setState(() => _isProcessing = false);

    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFDCFCE7),
                ),
                child: const Icon(Icons.check_circle, color: AppColors.success, size: 44),
              ),
              const SizedBox(height: 16),
              const Text(
                'Pembayaran Berhasil!',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Pembayaran peminjaman "${widget.loan.itemName}" telah dikonfirmasi.',
                style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryNavy,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('Kembali ke Riwayat', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loan = widget.loan;
    final totalCost = loan.totalCost;
    final formatter = DateFormat('dd MMM yyyy', 'id_ID');

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Pembayaran Peminjaman'),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status Banner
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: loan.paymentStatus == PaymentStatus.sudahDibayar
                          ? const Color(0xFFDCFCE7)
                          : AppColors.warningBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: loan.paymentStatus == PaymentStatus.sudahDibayar
                            ? AppColors.successBorder
                            : AppColors.warningBorder,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          loan.paymentStatus == PaymentStatus.sudahDibayar
                              ? Icons.check_circle
                              : Icons.pending_actions,
                          color: loan.paymentStatus == PaymentStatus.sudahDibayar
                              ? AppColors.success
                              : AppColors.warning,
                          size: 24,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                loan.paymentStatus.label,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: loan.paymentStatus == PaymentStatus.sudahDibayar
                                      ? AppColors.success
                                      : const Color(0xFF92400E),
                                ),
                              ),
                              if (loan.paymentStatus == PaymentStatus.sudahDibayar && loan.paidAt != null)
                                Text(
                                  'Dibayar via ${loan.paymentMethod} • ${formatter.format(loan.paidAt!)}',
                                  style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Ringkasan Transaksi
                  const Text(
                    'Ringkasan Transaksi',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Column(
                      children: [
                        _receiptRow('Barang', loan.itemName),
                        _receiptRow('Pemilik', loan.itemOwnerName),
                        _receiptRow('Jumlah Unit', '${loan.quantity} unit'),
                        _receiptRow('Periode Pinjam', '${formatter.format(loan.startDate)} – ${formatter.format(loan.endDate)}'),
                        _receiptRow('Lama Pinjam', '$_durationDays hari'),
                        _receiptRow('Harga / Unit / Hari', _formatCurrency(loan.rentalPricePerDay)),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Divider(),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total Biaya',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                            ),
                            Text(
                              _formatCurrency(totalCost),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: AppColors.primaryNavy,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Metode Pembayaran — hanya tampil jika belum dibayar
                  if (loan.paymentStatus == PaymentStatus.menungguPembayaran) ...[
                    const Text(
                      'Pilih Metode Pembayaran',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 10),
                    ..._methods.map((m) => _buildMethodTile(m)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlueLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline, size: 16, color: AppColors.primaryNavy),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Pembayaran ini adalah simulasi. '
                              'Dalam sistem nyata, akan dihubungkan ke payment gateway.',
                              style: const TextStyle(fontSize: 11, color: AppColors.primaryNavy),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  if (loan.paymentStatus == PaymentStatus.sudahDibayar) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.successBorder),
                      ),
                      child: Column(
                        children: [
                          const Icon(Icons.verified, color: AppColors.success, size: 36),
                          const SizedBox(height: 8),
                          const Text(
                            'Pembayaran Telah Dikonfirmasi',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.success),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Metode: ${loan.paymentMethod ?? "-"}',
                            style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),

          // Bottom Action
          if (loan.paymentStatus == PaymentStatus.menungguPembayaran)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 10,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Total: ${_formatCurrency(totalCost)}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryNavy,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      onPressed: _isProcessing ? null : _processPayment,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryNavy,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: _isProcessing
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.lock_outlined, size: 18),
                      label: Text(
                        _isProcessing ? 'Memproses Pembayaran...' : 'Bayar Sekarang · $_selectedMethod',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _receiptRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(label, style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMethodTile(Map<String, dynamic> method) {
    final isSelected = _selectedMethod == method['label'];
    return GestureDetector(
      onTap: () => setState(() => _selectedMethod = method['label']),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryBlueLight : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primaryNavy : AppColors.borderLight,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              method['icon'] as IconData,
              size: 22,
              color: isSelected ? AppColors.primaryNavy : AppColors.textSecondary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    method['label'] as String,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? AppColors.primaryNavy : AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    method['sub'] as String,
                    style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            if (isSelected) const Icon(Icons.check_circle, color: AppColors.primaryNavy, size: 20),
          ],
        ),
      ),
    );
  }
}

