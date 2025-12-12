import 'package:tracking_progress/domain/repositories/workout_repositories.dart';

class DeleteWorkoutUseCase {
  final WorkoutRepositories repository;

  DeleteWorkoutUseCase(this.repository);

  Future<void> call(String id) => repository.deleteWorkout(id);
}
