import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:tracking_progress/domain/usecase/delete_workout.dart';
import 'package:tracking_progress/domain/usecase/get_all_workouts.dart';
import 'package:tracking_progress/domain/usecase/watch_all_workouts.dart';
import 'bloc/workout_content_bloc.dart';
import 'bloc/workout_content_event.dart';
import 'view/dashboard_view.dart';

class WorkoutDashboardScreen extends StatelessWidget {
  const WorkoutDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => WorkoutContentBloc(
        getAllWorkouts: GetIt.I<GetAllWorkoutsUseCase>(),
        watchAllWorkouts: GetIt.I<WatchAllWorkoutsUseCase>(),
        deleteWorkout: GetIt.I<DeleteWorkoutUseCase>(),
      )..add(const WorkoutContentStarted()),
      child: const DashboardView(),
    );
  }
}
