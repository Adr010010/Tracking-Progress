import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:tracking_progress/domain/usecase/get_all_workouts.dart';
import 'package:tracking_progress/domain/usecase/watch_all_workouts.dart';
import 'bloc/workout_history_bloc.dart';
import 'bloc/workout_history_event.dart';
import 'view/history_view.dart';

class WorkoutHistoryScreen extends StatelessWidget {
  const WorkoutHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => WorkoutHistoryBloc(
        getAllWorkouts: GetIt.I<GetAllWorkoutsUseCase>(),
        watchAllWorkouts: GetIt.I<WatchAllWorkoutsUseCase>(),
      )..add(const WorkoutHistoryStarted()),
      child: const HistoryView(),
    );
  }
}
