import 'package:equatable/equatable.dart';

abstract class WorkoutHistoryEvent extends Equatable {
  const WorkoutHistoryEvent();

  @override
  List<Object?> get props => [];
}

class WorkoutHistoryStarted extends WorkoutHistoryEvent {
  const WorkoutHistoryStarted();
}

class WorkoutHistoryRefreshed extends WorkoutHistoryEvent {
  const WorkoutHistoryRefreshed();
}
