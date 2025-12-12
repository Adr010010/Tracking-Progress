import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tracking_progress/core/theme/app_colors.dart';
import 'package:tracking_progress/domain/entities/workout_entity.dart';
import 'package:tracking_progress/presentation/routers/app_routers.dart';
import '../bloc/workout_content_bloc.dart';
import '../bloc/workout_content_event.dart';
import '../bloc/workout_content_state.dart';
import '../widgets/workout_card.dart';
import '../widgets/header_section.dart';
import '../widgets/empty_state.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WorkoutContentBloc, WorkoutContentState>(
      builder: (context, state) {
        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: HeaderSection(
                greeting: _getGreeting(),
                subtitle: _getSubtitle(state.workouts.length),
                workoutCount: state.workouts.length,
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
            _buildContent(context, state),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        );
      },
    );
  }

  Widget _buildContent(BuildContext context, WorkoutContentState state) {
    switch (state.status) {
      case WorkoutContentStatus.initial:
      case WorkoutContentStatus.loading:
        return const SliverFillRemaining(
          child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
        );
      case WorkoutContentStatus.error:
        return SliverFillRemaining(
          child: EmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Ошибка загрузки',
            subtitle: state.errorMessage ?? 'Попробуйте позже',
          ),
        );
      case WorkoutContentStatus.empty:
        return const SliverFillRemaining(
          child: EmptyState(
            icon: Icons.fitness_center_rounded,
            title: 'Нет тренировок',
            subtitle: 'Добавьте первую тренировку\nнажав кнопку внизу',
          ),
        );
      case WorkoutContentStatus.loaded:
        return _buildWorkoutList(context, state.workouts);
    }
  }

  Widget _buildWorkoutList(BuildContext context, List<WorkoutEntity> workouts) {
    final sorted = List<WorkoutEntity>.from(workouts)
      ..sort((a, b) => b.date.compareTo(a.date));

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverList.separated(
        itemCount: sorted.length,
        separatorBuilder: (_, __) => const SizedBox(height: 16),
        itemBuilder: (context, index) => WorkoutCard(
          workout: sorted[index],
          index: index,
          onTap: () => Navigator.pushNamed(
            context,
            AppRoutes.workoutDetail,
            arguments: sorted[index].id,
          ),
          onDelete: () => context.read<WorkoutContentBloc>().add(
            WorkoutContentDeleted(sorted[index].id),
          ),
        ),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Доброе утро';
    if (hour < 18) return 'Добрый день';
    return 'Добрый вечер';
  }

  String _getSubtitle(int count) {
    if (count == 0) return 'Начните свой путь к цели';
    return 'Продолжайте в том же духе';
  }
}
