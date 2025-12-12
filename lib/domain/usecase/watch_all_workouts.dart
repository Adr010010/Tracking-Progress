import 'package:tracking_progress/domain/entities/workout_entity.dart';
import 'package:tracking_progress/domain/repositories/workout_repositories.dart';

class WatchAllWorkoutsUseCase {
  final WorkoutRepositories repository;

  WatchAllWorkoutsUseCase(this.repository);

  Stream<List<WorkoutEntity>> call() => repository.watchAllWorkouts();
}
