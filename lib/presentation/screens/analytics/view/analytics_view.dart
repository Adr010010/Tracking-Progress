import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tracking_progress/core/theme/app_colors.dart';
import 'package:tracking_progress/presentation/screens/workout_dashboard/widgets/empty_state.dart';
import '../bloc/analytics_bloc.dart';
import '../bloc/analytics_state.dart';
import '../widgets/summary_card.dart';
import '../widgets/stats_grid.dart';
import '../widgets/chart_card.dart';

class AnalyticsView extends StatelessWidget {
  const AnalyticsView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return BlocBuilder<AnalyticsBloc, AnalyticsState>(
      builder: (context, state) {
        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return Transform.translate(
                    offset: Offset(0, 20 * (1 - value)),
                    child: Opacity(opacity: value, child: child),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Text(
                    'Аналитика',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
            _buildContent(context, state),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        );
      },
    );
  }

  Widget _buildContent(BuildContext context, AnalyticsState state) {
    switch (state.status) {
      case AnalyticsStatus.initial:
      case AnalyticsStatus.loading:
        return const SliverFillRemaining(
          child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
        );
      case AnalyticsStatus.error:
        return SliverFillRemaining(
          child: EmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Ошибка',
            subtitle: state.errorMessage ?? 'Попробуйте позже',
          ),
        );
      case AnalyticsStatus.empty:
        return const SliverFillRemaining(
          child: EmptyState(
            icon: Icons.analytics_outlined,
            title: 'Нет данных',
            subtitle: 'Добавьте тренировки для аналитики',
          ),
        );
      case AnalyticsStatus.loaded:
        return _buildAnalytics(state);
    }
  }

  Widget _buildAnalytics(AnalyticsState state) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverList.list(
        children: [
          const SizedBox(height: 8),
          SummaryCard(
            totalChange: state.totalWeightChange ?? 0,
            workoutCount: state.weightHistory.length,
          ),
          const SizedBox(height: 20),
          StatsGrid(
            workoutCount: state.weightHistory.length,
            avgStart: state.averageStartWeight ?? 0,
            avgEnd: state.averageEndWeight ?? 0,
          ),
          const SizedBox(height: 20),
          ChartCard(data: state.weightHistory),
        ],
      ),
    );
  }
}
