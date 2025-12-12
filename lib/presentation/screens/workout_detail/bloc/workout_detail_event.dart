import 'package:equatable/equatable.dart';

abstract class WorkoutDetailEvent extends Equatable {
  const WorkoutDetailEvent();

  @override
  List<Object?> get props => [];
}

class WorkoutDetailStarted extends WorkoutDetailEvent {
  final String workoutId;
  const WorkoutDetailStarted(this.workoutId);

  @override
  List<Object?> get props => [workoutId];
}

class WorkoutDetailDeleted extends WorkoutDetailEvent {
  final String workoutId;
  const WorkoutDetailDeleted(this.workoutId);

  @override
  List<Object?> get props => [workoutId];
}
