import 'package:flutter/material.dart';
import 'package:tracking_progress/core/theme/app_colors.dart';
import '../bloc/analytics_state.dart';

class ChartCard extends StatefulWidget {
  final List<WeightProgress> data;

  const ChartCard({super.key, required this.data});

  @override
  State<ChartCard> createState() => _ChartCardState();
}

class _ChartCardState extends State<ChartCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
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
                child: const Icon(Icons.show_chart_rounded, size: 18, color: AppColors.primary),
              ),
              const SizedBox(width: 10),
              Text(
                'График прогресса',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return CustomPaint(
                  size: Size.infinite,
                  painter: _ChartPainter(
                    data: widget.data,
                    isDark: isDark,
                    progress: _animation.value,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _LegendItem(color: AppColors.primary, label: 'Старт'),
              const SizedBox(width: 24),
              _LegendItem(color: AppColors.success, label: 'Финиш'),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _ChartPainter extends CustomPainter {
  final List<WeightProgress> data;
  final bool isDark;
  final double progress;

  _ChartPainter({required this.data, required this.isDark, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    const padding = EdgeInsets.only(left: 45, right: 16, top: 8, bottom: 28);
    final chartRect = Rect.fromLTWH(
      padding.left,
      padding.top,
      size.width - padding.left - padding.right,
      size.height - padding.top - padding.bottom,
    );

    double minWeight = double.infinity;
    double maxWeight = double.negativeInfinity;
    for (final d in data) {
      if (d.startWeight < minWeight) minWeight = d.startWeight;
      if (d.endWeight < minWeight) minWeight = d.endWeight;
      if (d.startWeight > maxWeight) maxWeight = d.startWeight;
      if (d.endWeight > maxWeight) maxWeight = d.endWeight;
    }

    final range = maxWeight - minWeight;
    if (range < 0.1) {
      minWeight -= 1;
      maxWeight += 1;
    } else {
      minWeight -= range * 0.1;
      maxWeight += range * 0.1;
    }

    _drawGrid(canvas, chartRect, minWeight, maxWeight);
    _drawLine(canvas, chartRect, minWeight, maxWeight, AppColors.primary, true);
    _drawLine(canvas, chartRect, minWeight, maxWeight, AppColors.success, false);
  }

  void _drawGrid(Canvas canvas, Rect rect, double minVal, double maxVal) {
    final gridPaint = Paint()
      ..color = (isDark ? Colors.white : Colors.black).withOpacity(0.06)
      ..strokeWidth = 1;

    final textColor = (isDark ? Colors.white : Colors.black).withOpacity(0.4);

    const gridLines = 4;
    for (int i = 0; i <= gridLines; i++) {
      final y = rect.top + (rect.height / gridLines) * i;
      canvas.drawLine(Offset(rect.left, y), Offset(rect.right, y), gridPaint);

      final value = maxVal - ((maxVal - minVal) / gridLines) * i;
      final textPainter = TextPainter(
        text: TextSpan(
          text: value.toStringAsFixed(1),
          style: TextStyle(color: textColor, fontSize: 10),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(canvas, Offset(rect.left - textPainter.width - 8, y - textPainter.height / 2));
    }

    if (data.length > 1) {
      final step = data.length > 5 ? (data.length / 4).ceil() : 1;
      for (int i = 0; i < data.length; i += step) {
        final x = rect.left + (i / (data.length - 1)) * rect.width;
        final date = data[i].date;
        final label = '${date.day}/${date.month}';
        final textPainter = TextPainter(
          text: TextSpan(text: label, style: TextStyle(color: textColor, fontSize: 10)),
          textDirection: TextDirection.ltr,
        )..layout();
        textPainter.paint(canvas, Offset(x - textPainter.width / 2, rect.bottom + 8));
      }
    }
  }

  void _drawLine(Canvas canvas, Rect rect, double minVal, double maxVal, Color color, bool isStart) {
    if (data.isEmpty) return;

    final points = <Offset>[];
    for (int i = 0; i < data.length; i++) {
      final x = data.length == 1 
          ? rect.center.dx 
          : rect.left + (i / (data.length - 1)) * rect.width;
      final value = isStart ? data[i].startWeight : data[i].endWeight;
      final normalizedY = (value - minVal) / (maxVal - minVal);
      final y = rect.bottom - normalizedY * rect.height;
      points.add(Offset(x, y));
    }

    final animatedPoints = points.length > 1 
        ? points.sublist(0, (points.length * progress).ceil().clamp(1, points.length))
        : points;

    if (animatedPoints.length > 1) {
      final path = Path()..moveTo(animatedPoints.first.dx, animatedPoints.first.dy);
      for (int i = 1; i < animatedPoints.length; i++) {
        path.lineTo(animatedPoints[i].dx, animatedPoints[i].dy);
      }

      final fillPath = Path.from(path);
      fillPath.lineTo(animatedPoints.last.dx, rect.bottom);
      fillPath.lineTo(animatedPoints.first.dx, rect.bottom);
      fillPath.close();

      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withOpacity(0.2), color.withOpacity(0.0)],
        ).createShader(rect);
      canvas.drawPath(fillPath, fillPaint);

      final linePaint = Paint()
        ..color = color
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(path, linePaint);
    }

    final dotPaint = Paint()..color = color;
    final dotBorderPaint = Paint()
      ..color = isDark ? AppColors.surfaceDark : AppColors.surface
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    for (final point in animatedPoints) {
      canvas.drawCircle(point, 5, dotBorderPaint);
      canvas.drawCircle(point, 4, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ChartPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.data != data;
  }
}
