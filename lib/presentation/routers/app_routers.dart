import 'package:flutter/material.dart';
import 'package:tracking_progress/presentation/screens/add_new_workout/add_new_workout.dart';
import 'package:tracking_progress/presentation/screens/main/main_screen.dart';
import 'package:tracking_progress/presentation/screens/workout_detail/workout_detail_screen.dart';

class AppRoutes {
  static const String initial = '/';
  static const String addNewWorkout = '/addNewWorkout';
  static const String workoutDetail = '/workoutDetail';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const MainScreen(),
    addNewWorkout: (context) => const AddNewWorkout(),
  };

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case workoutDetail:
        final workoutId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => WorkoutDetailScreen(workoutId: workoutId),
        );
      default:
        return null;
    }
  }
}
