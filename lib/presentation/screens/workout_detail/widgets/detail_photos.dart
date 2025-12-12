import 'dart:io';
import 'package:flutter/material.dart';
import 'package:tracking_progress/core/theme/app_colors.dart';

class DetailPhotos extends StatelessWidget {
  final String? beforePhotoPath;
  final String? afterPhotoPath;

  const DetailPhotos({
    super.key,
    this.beforePhotoPath,
    this.afterPhotoPath,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (beforePhotoPath == null && afterPhotoPath == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.photo_library_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Фото прогресса',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color:
                      isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              if (beforePhotoPath != null)
                Expanded(child: _buildPhotoCard(context, beforePhotoPath!, 'До')),
              if (beforePhotoPath != null && afterPhotoPath != null)
                const SizedBox(width: 12),
              if (afterPhotoPath != null)
                Expanded(child: _buildPhotoCard(context, afterPhotoPath!, 'После')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoCard(BuildContext context, String path, String label) {
    return GestureDetector(
      onTap: () => _showFullPhoto(context, path, label),
      child: AspectRatio(
        aspectRatio: 3 / 4,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.file(
                File(path),
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: AppColors.divider,
                  child: const Icon(
                    Icons.broken_image_outlined,
                    color: AppColors.textHint,
                    size: 40,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 8,
              bottom: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFullPhoto(BuildContext context, String path, String label) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _FullPhotoScreen(path: path, label: label),
      ),
    );
  }
}

class _FullPhotoScreen extends StatelessWidget {
  final String path;
  final String label;

  const _FullPhotoScreen({required this.path, required this.label});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(label),
      ),
      body: Center(
        child: InteractiveViewer(
          child: Image.file(
            File(path),
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.broken_image_outlined,
              color: Colors.white54,
              size: 80,
            ),
          ),
        ),
      ),
    );
  }
}
