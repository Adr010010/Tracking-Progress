import 'package:flutter/material.dart';
import 'package:tracking_progress/core/theme/app_colors.dart';

class SummaryCard extends StatelessWidget {
  final double totalChange;
  final int workoutCount;

  const SummaryCard({
    super.key,
    required this.totalChange,
    required this.workoutCount,
  });

  @override
  Widget build(BuildContext context) {
    final isLoss = totalChange < 0;
    final color = isLoss ? AppColors.success : (totalChange > 0 ? AppColors.error : AppColors.primary);
    final icon = isLoss 
        ? Icons.trending_down_rounded 
        : totalChange > 0 
            ? Icons.trending_up_rounded 
            : Icons.trending_flat_rounded;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${totalChange >= 0 ? '+' : ''}${totalChange.toStringAsFixed(1)} кг',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'за $workoutCount тренировок',
                    style: TextStyle(
                      fontSize: 13,
                      color: Theme.of(context).brightness == Brightness.dark 
                          ? AppColors.textSecondaryDark 
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
