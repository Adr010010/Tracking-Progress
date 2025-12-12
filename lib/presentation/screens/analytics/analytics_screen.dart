import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:tracking_progress/domain/usecase/get_all_workouts.dart';
import 'package:tracking_progress/domain/usecase/watch_all_workouts.dart';
import 'bloc/analytics_bloc.dart';
import 'bloc/analytics_event.dart';
import 'view/analytics_view.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AnalyticsBloc(
        getAllWorkouts: GetIt.I<GetAllWorkoutsUseCase>(),
        watchAllWorkouts: GetIt.I<WatchAllWorkoutsUseCase>(),
      )..add(const AnalyticsStarted()),
      child: const AnalyticsView(),
    );
  }
}
