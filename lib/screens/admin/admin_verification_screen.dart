import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../services/app_state_provider.dart';
import '../../widgets/item_image_widget.dart';
import '../catalog/item_detail_screen.dart';

class AdminVerificationScreen extends StatelessWidget {
  const AdminVerificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppStateProvider>(context);
    final items = appState.items;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Verifikasi Data Barang'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ItemImageWidget(
                  imageUrl: item.imageUrl,
                  category: item.category,
                  itemName: item.name,
                  width: 68,
                  height: 68,
                  borderRadius: 10,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: item.isVerified ? AppColors.successBg : AppColors.warningBg,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: item.isVerified ? AppColors.successBorder : AppColors.warningBorder,
                              ),
                            ),
                            child: Text(
                              item.isVerified ? 'Terverifikasi' : 'Pending',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: item.isVerified ? AppColors.success : AppColors.warning,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Unit: ${item.ownerName} (${item.ownerDepartment})',
                        style: const TextStyle(fontSize: 11.5, color: AppColors.primaryNavyLight, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        'Stok: ${item.availableStock}/${item.totalStock} • Lokasi: ${item.location}',
                        style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ItemDetailScreen(item: item),
                                ),
                              );
                            },
                            child: const Text('Lihat Detail', style: TextStyle(fontSize: 12)),
                          ),
                          const SizedBox(width: 6),
                          ElevatedButton(
                            onPressed: () {
                              appState.setItemVerification(item.id, !item.isVerified);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Status verifikasi "${item.name}" diubah ke: ${!item.isVerified ? "Terverifikasi" : "Belum Terverifikasi"}',
                                  ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: item.isVerified ? AppColors.neutral : AppColors.success,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              visualDensity: VisualDensity.compact,
                            ),
                            child: Text(
                              item.isVerified ? 'Batalkan Verifikasi' : 'Verifikasi Barang',
                              style: const TextStyle(fontSize: 11.5, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
