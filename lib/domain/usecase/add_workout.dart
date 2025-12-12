import 'package:tracking_progress/domain/entities/workout_entity.dart';
import 'package:tracking_progress/domain/repositories/workout_repositories.dart';

class AddWorkoutUseCase {
  final WorkoutRepositories repository;

  AddWorkoutUseCase(this.repository);

  Future<void> call(WorkoutEntity workout) async {
    if (workout.startWeight <= 0 || workout.endWeight <= 0) {
      throw Exception('Weight must be greater than zero');
    } else {
      await repository.addWorkout(workout);
    }
  }
}
