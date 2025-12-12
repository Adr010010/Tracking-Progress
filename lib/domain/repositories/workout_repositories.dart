import 'package:tracking_progress/domain/entities/workout_entity.dart';

abstract class WorkoutRepositories {
  Future<List<WorkoutEntity>> getAllWorkouts();
  Future<WorkoutEntity?> getWorkoutById(String id);
  Future<void> addWorkout(WorkoutEntity workout);
  Future<void> updateWorkout(WorkoutEntity workout);
  Future<void> deleteWorkout(String id);

  Stream<List<WorkoutEntity>> watchAllWorkouts();
}
