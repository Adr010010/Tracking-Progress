import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:tracking_progress/domain/usecase/delete_workout.dart';
import 'package:tracking_progress/domain/usecase/get_workout_by_id.dart';
import 'bloc/workout_detail_bloc.dart';
import 'bloc/workout_detail_event.dart';
import 'view/detail_view.dart';

class WorkoutDetailScreen extends StatelessWidget {
  final String workoutId;

  const WorkoutDetailScreen({super.key, required this.workoutId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => WorkoutDetailBloc(
        getWorkoutById: GetIt.I<GetWorkoutByIdUseCase>(),
        deleteWorkout: GetIt.I<DeleteWorkoutUseCase>(),
      )..add(WorkoutDetailStarted(workoutId)),
      child: const DetailView(),
    );
  }
}
