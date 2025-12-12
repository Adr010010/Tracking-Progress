import 'package:equatable/equatable.dart';

enum AnalyticsStatus { initial, loading, loaded, empty, error }

class WeightProgress {
  final DateTime date;
  final double startWeight;
  final double endWeight;

  const WeightProgress({
    required this.date,
    required this.startWeight,
    required this.endWeight,
  });

  double get weightChange => endWeight - startWeight;
}

class AnalyticsState extends Equatable {
  final AnalyticsStatus status;
  final List<WeightProgress> weightHistory;
  final double? totalWeightChange;
  final double? averageStartWeight;
  final double? averageEndWeight;
  final String? errorMessage;

  const AnalyticsState({
    this.status = AnalyticsStatus.initial,
    this.weightHistory = const [],
    this.totalWeightChange,
    this.averageStartWeight,
    this.averageEndWeight,
    this.errorMessage,
  });

  AnalyticsState copyWith({
    AnalyticsStatus? status,
    List<WeightProgress>? weightHistory,
    double? totalWeightChange,
    double? averageStartWeight,
    double? averageEndWeight,
    String? errorMessage,
  }) {
    return AnalyticsState(
      status: status ?? this.status,
      weightHistory: weightHistory ?? this.weightHistory,
      totalWeightChange: totalWeightChange ?? this.totalWeightChange,
      averageStartWeight: averageStartWeight ?? this.averageStartWeight,
      averageEndWeight: averageEndWeight ?? this.averageEndWeight,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        weightHistory,
        totalWeightChange,
        averageStartWeight,
        averageEndWeight,
        errorMessage,
      ];
}
