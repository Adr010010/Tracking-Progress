import 'package:tracking_progress/domain/entities/workout_entity.dart';
import 'package:tracking_progress/domain/repositories/workout_repositories.dart';

class GetWorkoutByIdUseCase {
  final WorkoutRepositories repository;

  GetWorkoutByIdUseCase(this.repository);

  Future<WorkoutEntity?> call(String id) => repository.getWorkoutById(id);
}
