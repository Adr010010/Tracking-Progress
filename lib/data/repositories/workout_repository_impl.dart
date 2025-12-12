import 'package:hive/hive.dart';
import 'package:tracking_progress/data/models/workout_model.dart';
import 'package:tracking_progress/domain/entities/workout_entity.dart';
import 'package:tracking_progress/domain/repositories/workout_repositories.dart';

class WorkoutRepositoryImpl implements WorkoutRepositories {
  final Box<WorkoutModel> box;

  WorkoutRepositoryImpl(this.box);

  // Из модели в entity
  WorkoutEntity _toEntity(WorkoutModel model) {
    return WorkoutEntity(
      id: model.id,
      date: model.date,
      startWeight: model.startWeight,
      endWeight: model.endWeight,
      beforePhotoPath: model.beforePhotoPath,
      afterPhotoPath: model.afterPhotoPath,
      notes: model.notes,
      createdAt: model.createdAt,
      typeTraining: model.typeTraining,
    );
  }

  // Из entity в модель
  WorkoutModel _toModel(WorkoutEntity entity) {
    return WorkoutModel(
      id: entity.id,
      date: entity.date,
      startWeight: entity.startWeight,
      endWeight: entity.endWeight,
      beforePhotoPath: entity.beforePhotoPath,
      afterPhotoPath: entity.afterPhotoPath,
      notes: entity.notes,
      createdAt: entity.createdAt,
      typeTraining: entity.typeTraining,
    );
  }

  @override
  Future<List<WorkoutEntity>> getAllWorkouts() async {
    return box.values.map(_toEntity).toList();
  }

  @override
  Future<WorkoutEntity?> getWorkoutById(String id) async {
    final model = box.get(id);
    return model != null ? _toEntity(model) : null;
  }

  @override
  Future<void> addWorkout(WorkoutEntity workout) async {
    await box.put(workout.id, _toModel(workout));
  }

  @override
  Future<void> updateWorkout(WorkoutEntity workout) async {
    await box.put(workout.id, _toModel(workout));
  }

  @override
  Future<void> deleteWorkout(String id) async {
    await box.delete(id);
  }

  @override
  Stream<List<WorkoutEntity>> watchAllWorkouts() {
    return box.watch().map((_) => box.values.map(_toEntity).toList());
  }
}
