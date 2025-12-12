import 'package:equatable/equatable.dart';
import 'package:tracking_progress/domain/entities/workout_entity.dart';

enum WorkoutContentStatus { initial, loading, loaded, empty, error }

class WorkoutContentState extends Equatable {
  final WorkoutContentStatus status;
  final List<WorkoutEntity> workouts;
  final String? errorMessage;

  const WorkoutContentState({
    this.status = WorkoutContentStatus.initial,
    this.workouts = const [],
    this.errorMessage,
  });

  WorkoutContentState copyWith({
    WorkoutContentStatus? status,
    List<WorkoutEntity>? workouts,
    String? errorMessage,
  }) {
    return WorkoutContentState(
      status: status ?? this.status,
      workouts: workouts ?? this.workouts,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, workouts, errorMessage];
}
