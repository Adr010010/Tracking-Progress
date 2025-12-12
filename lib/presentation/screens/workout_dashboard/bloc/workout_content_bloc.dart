import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tracking_progress/domain/entities/workout_entity.dart';
import 'package:tracking_progress/domain/usecase/delete_workout.dart';
import 'package:tracking_progress/domain/usecase/get_all_workouts.dart';
import 'package:tracking_progress/domain/usecase/watch_all_workouts.dart';
import 'workout_content_event.dart';
import 'workout_content_state.dart';

class WorkoutContentBloc extends Bloc<WorkoutContentEvent, WorkoutContentState> {
  final GetAllWorkoutsUseCase getAllWorkouts;
  final WatchAllWorkoutsUseCase watchAllWorkouts;
  final DeleteWorkoutUseCase deleteWorkout;
  StreamSubscription? _subscription;

  WorkoutContentBloc({
    required this.getAllWorkouts,
    required this.watchAllWorkouts,
    required this.deleteWorkout,
  }) : super(const WorkoutContentState()) {
    on<WorkoutContentStarted>(_onStarted);
    on<WorkoutContentRefreshed>(_onRefreshed);
    on<WorkoutContentDeleted>(_onDeleted);
    on<_WorkoutContentUpdated>(_onUpdated);
  }

  Future<void> _onStarted(
    WorkoutContentStarted event,
    Emitter<WorkoutContentState> emit,
  ) async {
    emit(state.copyWith(status: WorkoutContentStatus.loading));
    await _loadWorkouts(emit);
    _subscribeToUpdates();
  }

  Future<void> _onRefreshed(
    WorkoutContentRefreshed event,
    Emitter<WorkoutContentState> emit,
  ) async {
    emit(state.copyWith(status: WorkoutContentStatus.loading));
    await _loadWorkouts(emit);
  }

  void _onUpdated(
    _WorkoutContentUpdated event,
    Emitter<WorkoutContentState> emit,
  ) {
    if (event.workouts.isEmpty) {
      emit(state.copyWith(status: WorkoutContentStatus.empty, workouts: []));
    } else {
      emit(state.copyWith(status: WorkoutContentStatus.loaded, workouts: event.workouts));
    }
  }

  Future<void> _onDeleted(
    WorkoutContentDeleted event,
    Emitter<WorkoutContentState> emit,
  ) async {
    try {
      await deleteWorkout(event.workoutId);
    } catch (e) {
      emit(state.copyWith(status: WorkoutContentStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> _loadWorkouts(Emitter<WorkoutContentState> emit) async {
    try {
      final workouts = await getAllWorkouts();
      
      if (workouts.isEmpty) {
        emit(state.copyWith(status: WorkoutContentStatus.empty, workouts: []));
      } else {
        emit(state.copyWith(status: WorkoutContentStatus.loaded, workouts: workouts));
      }
    } catch (e) {
      emit(state.copyWith(status: WorkoutContentStatus.error, errorMessage: e.toString()));
    }
  }

  void _subscribeToUpdates() {
    _subscription?.cancel();
    _subscription = watchAllWorkouts().listen(
      (workouts) => add(_WorkoutContentUpdated(workouts)),
    );
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}

// Приватный event для обновлений из stream
class _WorkoutContentUpdated extends WorkoutContentEvent {
  final List<WorkoutEntity> workouts;
  const _WorkoutContentUpdated(this.workouts);
}
