import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tracking_progress/core/theme/app_colors.dart';
import 'package:tracking_progress/domain/entities/workout_entity.dart';
import 'package:tracking_progress/presentation/screens/workout_dashboard/widgets/empty_state.dart';
import '../bloc/workout_history_bloc.dart';
import '../bloc/workout_history_state.dart';
import '../widgets/history_item.dart';

class HistoryView extends StatelessWidget {
  const HistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return BlocBuilder<WorkoutHistoryBloc, WorkoutHistoryState>(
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
                    'История',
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

  Widget _buildContent(BuildContext context, WorkoutHistoryState state) {
    switch (state.status) {
      case WorkoutHistoryStatus.initial:
      case WorkoutHistoryStatus.loading:
        return const SliverFillRemaining(
          child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
        );
      case WorkoutHistoryStatus.error:
        return SliverFillRemaining(
          child: EmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Ошибка',
            subtitle: state.errorMessage ?? 'Попробуйте позже',
          ),
        );
      case WorkoutHistoryStatus.empty:
        return const SliverFillRemaining(
          child: EmptyState(
            icon: Icons.history_rounded,
            title: 'История пуста',
            subtitle: 'Здесь будут ваши тренировки',
          ),
        );
      case WorkoutHistoryStatus.loaded:
        return _buildHistoryList(state.workouts);
    }
  }

  Widget _buildHistoryList(List<WorkoutEntity> workouts) {
    final grouped = <String, List<WorkoutEntity>>{};
    for (final workout in workouts) {
      final key = _monthKey(workout.date);
      grouped.putIfAbsent(key, () => []).add(workout);
    }

    final months = grouped.keys.toList();
    int globalIndex = 0;

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverList.builder(
        itemCount: months.length,
        itemBuilder: (context, index) {
          final month = months[index];
          final items = grouped[month]!;
          final startIndex = globalIndex;
          globalIndex += items.length;
          return _buildMonthSection(context, month, items, startIndex);
        },
      ),
    );
  }

  Widget _buildMonthSection(BuildContext context, String month, List<WorkoutEntity> workouts, int startIndex) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Text(
            month,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
            ),
          ),
        ),
        ...workouts.asMap().entries.map((entry) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: HistoryItem(
            workout: entry.value,
            index: startIndex + entry.key,
          ),
        )),
      ],
    );
  }

  String _monthKey(DateTime date) {
    const months = [
      'Январь', 'Февраль', 'Март', 'Апрель', 'Май', 'Июнь',
      'Июль', 'Август', 'Сентябрь', 'Октябрь', 'Ноябрь', 'Декабрь'
    ];
    return '${months[date.month - 1]} ${date.year}';
  }
}
