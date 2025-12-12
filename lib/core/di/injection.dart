import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';
import 'package:tracking_progress/data/models/workout_model.dart';
import 'package:tracking_progress/data/repositories/workout_repository_impl.dart';
import 'package:tracking_progress/domain/repositories/workout_repositories.dart';
import 'package:tracking_progress/domain/usecase/add_workout.dart';
import 'package:tracking_progress/domain/usecase/delete_workout.dart';
import 'package:tracking_progress/domain/usecase/get_all_workouts.dart';
import 'package:tracking_progress/domain/usecase/get_workout_by_id.dart';
import 'package:tracking_progress/domain/usecase/update_workout.dart';
import 'package:tracking_progress/domain/usecase/watch_all_workouts.dart';

final sl = GetIt.instance;

void setupDependencies() {
  sl.registerLazySingleton<Box<WorkoutModel>>(
    () => Hive.box<WorkoutModel>('workouts'),
  );

  sl.registerLazySingleton<WorkoutRepositories>(
    () => WorkoutRepositoryImpl(sl()),
  );

  sl.registerLazySingleton(() => GetAllWorkoutsUseCase(sl()));
  sl.registerLazySingleton(() => GetWorkoutByIdUseCase(sl()));
  sl.registerLazySingleton(() => AddWorkoutUseCase(sl()));
  sl.registerLazySingleton(() => UpdateWorkoutUseCase(sl()));
  sl.registerLazySingleton(() => DeleteWorkoutUseCase(sl()));
  sl.registerLazySingleton(() => WatchAllWorkoutsUseCase(sl()));
}
