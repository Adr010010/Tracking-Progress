import 'package:tracking_progress/domain/entities/workout_entity.dart';
import 'package:tracking_progress/domain/repositories/workout_repositories.dart';

class GetAllWorkoutsUseCase {
  final WorkoutRepositories repository;

  GetAllWorkoutsUseCase(this.repository);

  Future<List<WorkoutEntity>> call() => repository.getAllWorkouts();
}
