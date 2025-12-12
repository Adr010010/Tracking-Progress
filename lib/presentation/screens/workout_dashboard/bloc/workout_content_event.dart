import 'package:equatable/equatable.dart';

abstract class WorkoutContentEvent extends Equatable {
  const WorkoutContentEvent();

  @override
  List<Object?> get props => [];
}

class WorkoutContentStarted extends WorkoutContentEvent {
  const WorkoutContentStarted();
}

class WorkoutContentRefreshed extends WorkoutContentEvent {
  const WorkoutContentRefreshed();
}

class WorkoutContentDeleted extends WorkoutContentEvent {
  final String workoutId;
  const WorkoutContentDeleted(this.workoutId);

  @override
  List<Object?> get props => [workoutId];
}
