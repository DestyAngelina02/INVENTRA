import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import 'item_visual_placeholder.dart';

class ItemImageWidget extends StatelessWidget {
  final String imageUrl;
  final String category;
  final String itemName;
  final double? width;
  final double? height;
  final double borderRadius;
  final BoxFit fit;

  const ItemImageWidget({
    super.key,
    required this.imageUrl,
    required this.category,
    required this.itemName,
    this.width,
    this.height,
    this.borderRadius = 10,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty || !imageUrl.startsWith('http')) {
      return ItemVisualPlaceholder(
        category: category,
        itemName: itemName,
        size: height ?? 82,
        borderRadius: borderRadius,
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.surfaceMuted,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Image.network(
          imageUrl,
          width: width,
          height: height,
          fit: fit,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              width: width,
              height: height,
              color: AppColors.primaryBlueLight.withValues(alpha: 0.3),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                            loadingProgress.expectedTotalBytes!
                        : null,
                    color: AppColors.primaryNavyLight,
                  ),
                ),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            // Graceful fallback to styled visual placeholder with icon
            return ItemVisualPlaceholder(
              category: category,
              itemName: itemName,
              size: height ?? 82,
              borderRadius: borderRadius,
            );
          },
        ),
      ),
    );
  }
}

