import 'package:equatable/equatable.dart';

abstract class AddWorkoutEvent extends Equatable {
  const AddWorkoutEvent();

  @override
  List<Object?> get props => [];
}

class AddWorkoutSubmitted extends AddWorkoutEvent {
  final DateTime date;
  final String typeTraining;
  final double startWeight;
  final double endWeight;
  final String notes;
  final String? beforePhotoPath;
  final String? afterPhotoPath;

  const AddWorkoutSubmitted({
    required this.date,
    required this.typeTraining,
    required this.startWeight,
    required this.endWeight,
    required this.notes,
    this.beforePhotoPath,
    this.afterPhotoPath,
  });

  @override
  List<Object?> get props => [date, typeTraining, startWeight, endWeight, notes, beforePhotoPath, afterPhotoPath];
}
