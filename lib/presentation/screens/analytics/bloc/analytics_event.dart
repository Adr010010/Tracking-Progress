import 'package:equatable/equatable.dart';

abstract class AnalyticsEvent extends Equatable {
  const AnalyticsEvent();

  @override
  List<Object?> get props => [];
}

class AnalyticsStarted extends AnalyticsEvent {
  const AnalyticsStarted();
}

class AnalyticsRefreshed extends AnalyticsEvent {
  const AnalyticsRefreshed();
}
