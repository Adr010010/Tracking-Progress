import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tracking_progress/domain/entities/workout_entity.dart';
import 'package:tracking_progress/domain/usecase/get_all_workouts.dart';
import 'package:tracking_progress/domain/usecase/watch_all_workouts.dart';
import 'workout_history_event.dart';
import 'workout_history_state.dart';

class WorkoutHistoryBloc extends Bloc<WorkoutHistoryEvent, WorkoutHistoryState> {
  final GetAllWorkoutsUseCase getAllWorkouts;
  final WatchAllWorkoutsUseCase watchAllWorkouts;
  StreamSubscription? _subscription;

  WorkoutHistoryBloc({
    required this.getAllWorkouts,
    required this.watchAllWorkouts,
  }) : super(const WorkoutHistoryState()) {
    on<WorkoutHistoryStarted>(_onStarted);
    on<WorkoutHistoryRefreshed>(_onRefreshed);
    on<_WorkoutHistoryUpdated>(_onUpdated);
  }

  Future<void> _onStarted(
    WorkoutHistoryStarted event,
    Emitter<WorkoutHistoryState> emit,
  ) async {
    emit(state.copyWith(status: WorkoutHistoryStatus.loading));
    await _loadWorkouts(emit);
    _subscribeToUpdates();
  }

  Future<void> _onRefreshed(
    WorkoutHistoryRefreshed event,
    Emitter<WorkoutHistoryState> emit,
  ) async {
    emit(state.copyWith(status: WorkoutHistoryStatus.loading));
    await _loadWorkouts(emit);
  }

  void _onUpdated(
    _WorkoutHistoryUpdated event,
    Emitter<WorkoutHistoryState> emit,
  ) {
    if (event.workouts.isEmpty) {
      emit(state.copyWith(status: WorkoutHistoryStatus.empty, workouts: []));
    } else {
      emit(state.copyWith(status: WorkoutHistoryStatus.loaded, workouts: event.workouts));
    }
  }

  Future<void> _loadWorkouts(Emitter<WorkoutHistoryState> emit) async {
    try {
      final workouts = await getAllWorkouts();
      // Сортируем по дате (новые сверху)
      workouts.sort((a, b) => b.date.compareTo(a.date));
      
      if (workouts.isEmpty) {
        emit(state.copyWith(status: WorkoutHistoryStatus.empty, workouts: []));
      } else {
        emit(state.copyWith(status: WorkoutHistoryStatus.loaded, workouts: workouts));
      }
    } catch (e) {
      emit(state.copyWith(status: WorkoutHistoryStatus.error, errorMessage: e.toString()));
    }
  }

  void _subscribeToUpdates() {
    _subscription?.cancel();
    _subscription = watchAllWorkouts().listen(
      (workouts) => add(_WorkoutHistoryUpdated(workouts)),
    );
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}

class _WorkoutHistoryUpdated extends WorkoutHistoryEvent {
  final List<WorkoutEntity> workouts;
  const _WorkoutHistoryUpdated(this.workouts);
}
