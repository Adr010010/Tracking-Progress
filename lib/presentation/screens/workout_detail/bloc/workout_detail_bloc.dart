import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tracking_progress/domain/usecase/delete_workout.dart';
import 'package:tracking_progress/domain/usecase/get_workout_by_id.dart';
import 'workout_detail_event.dart';
import 'workout_detail_state.dart';

class WorkoutDetailBloc extends Bloc<WorkoutDetailEvent, WorkoutDetailState> {
  final GetWorkoutByIdUseCase getWorkoutById;
  final DeleteWorkoutUseCase deleteWorkout;

  WorkoutDetailBloc({
    required this.getWorkoutById,
    required this.deleteWorkout,
  }) : super(const WorkoutDetailState()) {
    on<WorkoutDetailStarted>(_onStarted);
    on<WorkoutDetailDeleted>(_onDeleted);
  }

  Future<void> _onStarted(
    WorkoutDetailStarted event,
    Emitter<WorkoutDetailState> emit,
  ) async {
    emit(state.copyWith(status: WorkoutDetailStatus.loading));
    try {
      final workout = await getWorkoutById(event.workoutId);
      if (workout != null) {
        emit(state.copyWith(status: WorkoutDetailStatus.loaded, workout: workout));
      } else {
        emit(state.copyWith(status: WorkoutDetailStatus.error, errorMessage: 'Тренировка не найдена'));
      }
    } catch (e) {
      emit(state.copyWith(status: WorkoutDetailStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> _onDeleted(
    WorkoutDetailDeleted event,
    Emitter<WorkoutDetailState> emit,
  ) async {
    try {
      await deleteWorkout(event.workoutId);
      emit(state.copyWith(status: WorkoutDetailStatus.deleted));
    } catch (e) {
      emit(state.copyWith(status: WorkoutDetailStatus.error, errorMessage: e.toString()));
    }
  }
}
