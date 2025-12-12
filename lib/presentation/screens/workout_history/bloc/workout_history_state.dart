import 'package:equatable/equatable.dart';
import 'package:tracking_progress/domain/entities/workout_entity.dart';

enum WorkoutHistoryStatus { initial, loading, loaded, empty, error }

class WorkoutHistoryState extends Equatable {
  final WorkoutHistoryStatus status;
  final List<WorkoutEntity> workouts;
  final String? errorMessage;

  const WorkoutHistoryState({
    this.status = WorkoutHistoryStatus.initial,
    this.workouts = const [],
    this.errorMessage,
  });

  WorkoutHistoryState copyWith({
    WorkoutHistoryStatus? status,
    List<WorkoutEntity>? workouts,
    String? errorMessage,
  }) {
    return WorkoutHistoryState(
      status: status ?? this.status,
      workouts: workouts ?? this.workouts,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, workouts, errorMessage];
}
