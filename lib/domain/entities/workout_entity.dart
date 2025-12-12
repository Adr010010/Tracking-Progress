class WorkoutEntity {
  final String id;
  final DateTime date;
  final String typeTraining;
  final double startWeight;
  final double endWeight;
  final String? beforePhotoPath;
  final String? afterPhotoPath;
  final String notes;
  final DateTime createdAt;
  WorkoutEntity({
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
