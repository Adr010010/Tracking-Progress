import 'package:equatable/equatable.dart';

enum AddWorkoutStatus { initial, loading, success, error }

class AddWorkoutState extends Equatable {
  final AddWorkoutStatus status;
  final String? errorMessage;

  const AddWorkoutState({
    this.status = AddWorkoutStatus.initial,
    this.errorMessage,
  });

  AddWorkoutState copyWith({
    AddWorkoutStatus? status,
    String? errorMessage,
  }) {
    return AddWorkoutState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, errorMessage];
}
