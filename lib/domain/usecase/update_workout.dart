import 'package:tracking_progress/domain/entities/workout_entity.dart';
import 'package:tracking_progress/domain/repositories/workout_repositories.dart';

class UpdateWorkoutUseCase {
  final WorkoutRepositories repository;

  UpdateWorkoutUseCase(this.repository);

  Future<void> call(WorkoutEntity workout) => repository.updateWorkout(workout);
}
