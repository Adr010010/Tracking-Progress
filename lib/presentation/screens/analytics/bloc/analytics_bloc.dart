import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tracking_progress/domain/usecase/get_all_workouts.dart';
import 'package:tracking_progress/domain/usecase/watch_all_workouts.dart';
import 'package:tracking_progress/domain/entities/workout_entity.dart';
import 'analytics_event.dart';
import 'analytics_state.dart';

class AnalyticsBloc extends Bloc<AnalyticsEvent, AnalyticsState> {
  final GetAllWorkoutsUseCase getAllWorkouts;
  final WatchAllWorkoutsUseCase watchAllWorkouts;
  StreamSubscription? _subscription;

  AnalyticsBloc({
    required this.getAllWorkouts,
    required this.watchAllWorkouts,
  }) : super(const AnalyticsState()) {
    on<AnalyticsStarted>(_onStarted);
    on<AnalyticsRefreshed>(_onRefreshed);
    on<_AnalyticsUpdated>(_onUpdated);
  }

  Future<void> _onStarted(
    AnalyticsStarted event,
    Emitter<AnalyticsState> emit,
  ) async {
    emit(state.copyWith(status: AnalyticsStatus.loading));
    await _loadAnalytics(emit);
    _subscribeToUpdates();
  }

  Future<void> _onRefreshed(
    AnalyticsRefreshed event,
    Emitter<AnalyticsState> emit,
  ) async {
    emit(state.copyWith(status: AnalyticsStatus.loading));
    await _loadAnalytics(emit);
  }

  void _onUpdated(
    _AnalyticsUpdated event,
    Emitter<AnalyticsState> emit,
  ) {
    _calculateAndEmit(event.workouts, emit);
  }

  Future<void> _loadAnalytics(Emitter<AnalyticsState> emit) async {
    try {
      final workouts = await getAllWorkouts();
      _calculateAndEmit(workouts, emit);
    } catch (e) {
      emit(state.copyWith(
        status: AnalyticsStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  void _calculateAndEmit(
    List<WorkoutEntity> workouts,
    Emitter<AnalyticsState> emit,
  ) {
    if (workouts.isEmpty) {
      emit(state.copyWith(status: AnalyticsStatus.empty, weightHistory: []));
      return;
    }

    // Сортируем по дате
    final sorted = List<WorkoutEntity>.from(workouts)
      ..sort((a, b) => a.date.compareTo(b.date));

    final weightHistory = sorted
        .map((w) => WeightProgress(
              date: w.date,
              startWeight: w.startWeight,
              endWeight: w.endWeight,
            ))
        .toList();

    // Считаем статистику
    final totalStartWeight =
        workouts.fold<double>(0, (sum, w) => sum + w.startWeight);
    final totalEndWeight =
        workouts.fold<double>(0, (sum, w) => sum + w.endWeight);

    final avgStart = totalStartWeight / workouts.length;
    final avgEnd = totalEndWeight / workouts.length;

    // Общее изменение веса (первый startWeight vs последний endWeight)
    final totalChange = sorted.last.endWeight - sorted.first.startWeight;

    emit(state.copyWith(
      status: AnalyticsStatus.loaded,
      weightHistory: weightHistory,
      totalWeightChange: totalChange,
      averageStartWeight: avgStart,
      averageEndWeight: avgEnd,
    ));
  }

  void _subscribeToUpdates() {
    _subscription?.cancel();
    _subscription = watchAllWorkouts().listen(
      (workouts) => add(_AnalyticsUpdated(workouts)),
    );
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}

class _AnalyticsUpdated extends AnalyticsEvent {
  final List<WorkoutEntity> workouts;
  const _AnalyticsUpdated(this.workouts);
}
