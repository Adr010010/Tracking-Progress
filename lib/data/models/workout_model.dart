import 'package:hive/hive.dart';
part 'workout_model.g.dart';

@HiveType(typeId: 0)
class WorkoutModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime date;

  @HiveField(2)
  String typeTraining;

  @HiveField(3)
  final double startWeight;

  @HiveField(4)
  final double endWeight;

  @HiveField(5)
  final String? beforePhotoPath;

  @HiveField(6)
  final String? afterPhotoPath;

  @HiveField(7)
  final String notes;

  @HiveField(8)
  final DateTime createdAt;

  WorkoutModel({
    required this.id,
    required this.date,
    required this.typeTraining,
    required this.startWeight,
    required this.endWeight,
    this.beforePhotoPath,
    this.afterPhotoPath,
    required this.notes,
    required this.createdAt,
  });
}
