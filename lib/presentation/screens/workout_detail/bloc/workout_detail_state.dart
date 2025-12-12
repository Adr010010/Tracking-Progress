import 'package:equatable/equatable.dart';
import 'package:tracking_progress/domain/entities/workout_entity.dart';

enum WorkoutDetailStatus { initial, loading, loaded, deleted, error }

class WorkoutDetailState extends Equatable {
  final WorkoutDetailStatus status;
  final WorkoutEntity? workout;
  final String? errorMessage;

  const WorkoutDetailState({
    this.status = WorkoutDetailStatus.initial,
    this.workout,
    this.errorMessage,
  });

  WorkoutDetailState copyWith({
    WorkoutDetailStatus? status,
    WorkoutEntity? workout,
    String? errorMessage,
  }) {
    return WorkoutDetailState(
      status: status ?? this.status,
      workout: workout ?? this.workout,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, workout, errorMessage];
}
