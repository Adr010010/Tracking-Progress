import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:sizer/sizer.dart';
import 'package:tracking_progress/core/di/injection.dart';
import 'package:tracking_progress/core/theme/app_theme.dart';
import 'package:tracking_progress/data/models/workout_model.dart';
import 'package:tracking_progress/presentation/routers/app_routers.dart';
import 'package:tracking_progress/presentation/widgets/error_details.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(WorkoutModelAdapter());
  await Hive.openBox<WorkoutModel>('workouts');
  setupDependencies();
  bool hasShownError = false;

  ErrorWidget.builder = (FlutterErrorDetails details) {
    if (!hasShownError) {
      hasShownError = true;

      Future.delayed(Duration(seconds: 5), () {
        hasShownError = false;
      });

      return ErrorDetailsScreen(errorDetails: details);
    }
    return SizedBox.shrink();
  };
  Future.wait([
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]),
  ]).then((value) {
    runApp(MyApp());
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Sizer(
      builder: (context, orientation, screenType) {
        return MaterialApp(
          title: 'Tracking Progress',
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.system,
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(1.0)),
              child: child!,
            );
          },
          debugShowCheckedModeBanner: false,
          routes: AppRoutes.routes,
          onGenerateRoute: AppRoutes.onGenerateRoute,
          initialRoute: AppRoutes.initial,
        );
      },
    );
  }
}
