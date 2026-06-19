import 'package:equatable/equatable.dart';

abstract class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

class HomeStarted extends HomeEvent {
  const HomeStarted();
}

class HomeRefresh extends HomeEvent {
  const HomeRefresh();
}

class HomeCurrencyUpdated extends HomeEvent {
  const HomeCurrencyUpdated(this.currencyCode);

  final String currencyCode;

  @override
  List<Object?> get props => [currencyCode];
}
