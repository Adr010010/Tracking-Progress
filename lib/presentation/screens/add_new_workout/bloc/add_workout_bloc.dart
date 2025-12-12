import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tracking_progress/domain/entities/workout_entity.dart';
import 'package:tracking_progress/domain/usecase/add_workout.dart';
import 'package:uuid/uuid.dart';
import 'add_workout_event.dart';
import 'add_workout_state.dart';

class AddWorkoutBloc extends Bloc<AddWorkoutEvent, AddWorkoutState> {
  final AddWorkoutUseCase addWorkout;

  AddWorkoutBloc({required this.addWorkout}) : super(const AddWorkoutState()) {
    on<AddWorkoutSubmitted>(_onSubmitted);
  }

  Future<void> _onSubmitted(
    AddWorkoutSubmitted event,
    Emitter<AddWorkoutState> emit,
  ) async {
    emit(state.copyWith(status: AddWorkoutStatus.loading));

    try {
      final workout = WorkoutEntity(
        id: const Uuid().v4(),
        date: event.date,
        typeTraining: event.typeTraining,
        startWeight: event.startWeight,
        endWeight: event.endWeight,
        notes: event.notes,
        beforePhotoPath: event.beforePhotoPath,
        afterPhotoPath: event.afterPhotoPath,
        createdAt: DateTime.now(),
      );

      await addWorkout(workout);
      emit(state.copyWith(status: AddWorkoutStatus.success));
    } catch (e) {
      emit(state.copyWith(
        status: AddWorkoutStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }
}
