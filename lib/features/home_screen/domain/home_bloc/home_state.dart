import 'package:equatable/equatable.dart';
import 'package:paytrack/features/home_screen/data/models/home_summary.dart';

enum HomeStatus { initial, loading, loaded, failure }

class HomeState extends Equatable {
  const HomeState({
    this.status = HomeStatus.initial,
    this.summary = HomeSummary.empty,
    this.failureMessage,
  });

  final HomeStatus status;
  final HomeSummary summary;
  final String? failureMessage;

  HomeState copyWith({
    HomeStatus? status,
    HomeSummary? summary,
    String? failureMessage,
    bool clearFailureMessage = false,
  }) {
    return HomeState(
      status: status ?? this.status,
      summary: summary ?? this.summary,
      failureMessage:
          clearFailureMessage ? null : failureMessage ?? this.failureMessage,
    );
  }

  @override
  List<Object?> get props => [status, summary, failureMessage];
}
