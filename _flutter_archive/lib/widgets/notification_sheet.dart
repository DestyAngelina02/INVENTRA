import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../constants/app_colors.dart';
import '../models/loan_model.dart';
import '../services/app_state_provider.dart';

class NotificationSheet extends StatelessWidget {
  final AppStateProvider appState;

  const NotificationSheet({super.key, required this.appState});

  static void show(BuildContext context, AppStateProvider appState) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => NotificationSheet(appState: appState),
    );
  }

  @override
  Widget build(BuildContext context) {
    final incoming = appState.incomingLoanRequests;
    final myLoans = appState.myLoans;
    final dateFormat = DateFormat('dd MMM, HH:mm');

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.75,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderMedium,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.notifications_active_rounded, color: Color(0xFF2563EB), size: 22),
                  SizedBox(width: 8),
                  Text(
                    'Pusat Pemberitahuan',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlueLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${incoming.length + myLoans.length} Pesan',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF2563EB),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Informasi pengajuan, persetujuan, dan pengembalian aset Polinela',
            style: TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
          const Divider(height: 24),

          // Notifications List
          Expanded(
            child: ListView(
              children: [
                // Incoming loan requests (actionable notifications)
                if (incoming.isNotEmpty) ...[
                  const Text(
                    'Permintaan Masuk Perlu Tindakan',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...incoming.take(3).map((l) => _buildNotificationTile(
                    title: 'Permintaan Pinjam: ${l.itemName}',
                    subtitle: 'Diajukan oleh ${l.borrowerName} (${l.borrowerUnit}) untuk ${l.quantity} unit.',
                    time: dateFormat.format(l.createdAt),
                    icon: Icons.assignment_late_outlined,
                    iconColor: const Color(0xFFF59E0B),
                    bgColor: const Color(0xFFFFFBEB),
                  )),
                  const SizedBox(height: 14),
                ],

                // My loans status updates
                const Text(
                  'Status Pengajuan Anda',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                ...myLoans.take(4).map((l) {
                  final isApproved = l.status == LoanStatus.disetujui;
                  final isBorrowing = l.status == LoanStatus.sedangDipinjam;

                  return _buildNotificationTile(
                    title: l.itemName,
                    subtitle: 'Status saat ini: ${l.status.label}. Pemilik: ${l.itemOwnerName}.',
                    time: dateFormat.format(l.createdAt),
                    icon: isApproved
                        ? Icons.check_circle_outline
                        : (isBorrowing ? Icons.sync : Icons.hourglass_top),
                    iconColor: isApproved
                        ? const Color(0xFF10B981)
                        : (isBorrowing ? const Color(0xFF2563EB) : const Color(0xFFF59E0B)),
                    bgColor: isApproved
                        ? const Color(0xFFECFDF5)
                        : const Color(0xFFEFF6FF),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationTile({
    required String title,
    required String subtitle,
    required String time,
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: iconColor.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      time,
                      style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary, height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

