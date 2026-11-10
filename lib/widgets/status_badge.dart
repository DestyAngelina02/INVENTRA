import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../models/inventory_item.dart';
import '../models/loan_model.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final Color textColor;
  final Color backgroundColor;
  final Color borderColor;
  final IconData? icon;

  const StatusBadge({
    super.key,
    required this.label,
    required this.textColor,
    required this.backgroundColor,
    required this.borderColor,
    this.icon,
  });

  factory StatusBadge.forItem(ItemStatus status) {
    switch (status) {
      case ItemStatus.tersedia:
        return const StatusBadge(
          label: 'Tersedia',
          textColor: AppColors.success,
          backgroundColor: AppColors.successBg,
          borderColor: AppColors.successBorder,
          icon: Icons.check_circle_outline,
        );
      case ItemStatus.terbatas:
        return const StatusBadge(
          label: 'Stok Terbatas',
          textColor: AppColors.warning,
          backgroundColor: AppColors.warningBg,
          borderColor: AppColors.warningBorder,
          icon: Icons.error_outline,
        );
      case ItemStatus.habisDipinjam:
        return const StatusBadge(
          label: 'Habis Dipinjam',
          textColor: AppColors.danger,
          backgroundColor: AppColors.dangerBg,
          borderColor: AppColors.dangerBorder,
          icon: Icons.cancel_outlined,
        );
    }
  }

  factory StatusBadge.forLoan(LoanStatus status) {
    switch (status) {
      case LoanStatus.menungguPersetujuan:
        return const StatusBadge(
          label: 'Menunggu Persetujuan',
          textColor: AppColors.warning,
          backgroundColor: AppColors.warningBg,
          borderColor: AppColors.warningBorder,
          icon: Icons.hourglass_top,
        );
      case LoanStatus.disetujui:
        return const StatusBadge(
          label: 'Disetujui',
          textColor: AppColors.info,
          backgroundColor: AppColors.infoBg,
          borderColor: AppColors.infoBorder,
          icon: Icons.check_circle_outline,
        );
      case LoanStatus.ditolak:
        return const StatusBadge(
          label: 'Ditolak',
          textColor: AppColors.danger,
          backgroundColor: AppColors.dangerBg,
          borderColor: AppColors.dangerBorder,
          icon: Icons.close,
        );
      case LoanStatus.sedangDipinjam:
        return const StatusBadge(
          label: 'Sedang Dipinjam',
          textColor: AppColors.primaryNavy,
          backgroundColor: AppColors.primaryBlueLight,
          borderColor: Color(0xFFB8D3FE),
          icon: Icons.sync,
        );
      case LoanStatus.menungguKonfirmasiPengembalian:
        return const StatusBadge(
          label: 'Menunggu Konfirmasi',
          textColor: Color(0xFFD97706),
          backgroundColor: Color(0xFFFEF3C7),
          borderColor: Color(0xFFFDE68A),
          icon: Icons.assignment_return_outlined,
        );
      case LoanStatus.selesai:
        return const StatusBadge(
          label: 'Selesai',
          textColor: AppColors.success,
          backgroundColor: AppColors.successBg,
          borderColor: AppColors.successBorder,
          icon: Icons.task_alt,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: textColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

