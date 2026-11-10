import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class ItemVisualPlaceholder extends StatelessWidget {
  final String category;
  final String itemName;
  final double size;
  final double borderRadius;

  const ItemVisualPlaceholder({
    super.key,
    required this.category,
    required this.itemName,
    this.size = 72,
    this.borderRadius = 12,
  });

  IconData _getIconForCategory() {
    final lowerName = itemName.toLowerCase();
    if (lowerName.contains('proyektor') || lowerName.contains('projector')) {
      return Icons.videocam_outlined;
    } else if (lowerName.contains('switch') || lowerName.contains('router') || lowerName.contains('kabel')) {
      return Icons.router_outlined;
    } else if (lowerName.contains('sound') || lowerName.contains('speaker') || lowerName.contains('mic')) {
      return Icons.speaker_group_outlined;
    } else if (lowerName.contains('drone')) {
      return Icons.flight_takeoff_outlined;
    } else if (lowerName.contains('tenda') || lowerName.contains('kemah')) {
      return Icons.holiday_village_outlined;
    } else if (lowerName.contains('kamera') || lowerName.contains('canon')) {
      return Icons.photo_camera_outlined;
    } else if (lowerName.contains('sensor') || lowerName.contains('esp32') || lowerName.contains('iot')) {
      return Icons.memory_outlined;
    } else if (lowerName.contains('laboratorium') || lowerName.contains('refrakto')) {
      return Icons.science_outlined;
    }

    switch (category) {
      case 'Audio & Visual':
        return Icons.tv_outlined;
      case 'Elektronik & IT':
        return Icons.devices_outlined;
      case 'Tenda & Perlengkapan Acara':
        return Icons.storefront_outlined;
      case 'Alat Laboratorium':
        return Icons.biotech_outlined;
      case 'Dokumentasi & Multimedia':
        return Icons.camera_alt_outlined;
      case 'Alat Olahraga':
        return Icons.sports_basketball_outlined;
      default:
        return Icons.inventory_2_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: AppColors.borderLight),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryBlueLight.withValues(alpha: 0.4),
            AppColors.surfaceMuted,
          ],
        ),
      ),
      child: Center(
        child: Icon(
          _getIconForCategory(),
          size: size * 0.46,
          color: AppColors.primaryNavyLight,
        ),
      ),
    );
  }
}
