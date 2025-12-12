import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tracking_progress/core/theme/app_colors.dart';
import 'package:tracking_progress/domain/entities/workout_entity.dart';
import 'package:tracking_progress/presentation/screens/workout_dashboard/widgets/empty_state.dart';
import '../bloc/workout_detail_bloc.dart';
import '../bloc/workout_detail_event.dart';
import '../bloc/workout_detail_state.dart';
import '../widgets/detail_header.dart';
import '../widgets/detail_notes.dart';
import '../widgets/detail_photos.dart';

class DetailView extends StatelessWidget {
  const DetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocConsumer<WorkoutDetailBloc, WorkoutDetailState>(
      listener: (context, state) {
        if (state.status == WorkoutDetailStatus.deleted) {
          Navigator.pop(context, true);
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Детали тренировки'),
            actions: [
              if (state.status == WorkoutDetailStatus.loaded)
                IconButton(
                  onPressed: () => _showDeleteConfirmation(context, state.workout!.id),
                  icon: const Icon(Icons.delete_outline_rounded),
                  color: AppColors.error,
                ),
            ],
          ),
          body: _buildBody(context, state, isDark),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, WorkoutDetailState state, bool isDark) {
    switch (state.status) {
      case WorkoutDetailStatus.initial:
      case WorkoutDetailStatus.loading:
        return const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        );
      case WorkoutDetailStatus.error:
        return EmptyState(
          icon: Icons.error_outline_rounded,
          title: 'Ошибка',
          subtitle: state.errorMessage ?? 'Попробуйте позже',
        );
      case WorkoutDetailStatus.deleted:
        return const SizedBox.shrink();
      case WorkoutDetailStatus.loaded:
        return _buildContent(state.workout!);
    }
  }

  Widget _buildContent(WorkoutEntity workout) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          DetailHeader(workout: workout),
          const SizedBox(height: 16),
          DetailPhotos(
            beforePhotoPath: workout.beforePhotoPath,
            afterPhotoPath: workout.afterPhotoPath,
          ),
          if (workout.beforePhotoPath != null || workout.afterPhotoPath != null)
            const SizedBox(height: 16),
          DetailNotes(notes: workout.notes),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Future<void> _showDeleteConfirmation(BuildContext context, String workoutId) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Удалить тренировку?',
          style: TextStyle(
            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
          ),
        ),
        content: Text(
          'Это действие нельзя отменить',
          style: TextStyle(
            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Отмена',
              style: TextStyle(
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Удалить', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      HapticFeedback.mediumImpact();
      context.read<WorkoutDetailBloc>().add(WorkoutDetailDeleted(workoutId));
    }
  }
}
