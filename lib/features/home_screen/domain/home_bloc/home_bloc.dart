import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paytrack/core/business/business_settings_store.dart';
import 'package:paytrack/core/error/error_handler.dart';
import 'package:paytrack/features/home_screen/data/repo/home_repository.dart';
import 'package:paytrack/features/home_screen/domain/home_bloc/home_event.dart';
import 'package:paytrack/features/home_screen/domain/home_bloc/home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc({HomeRepository? homeRepository})
      : _homeRepository = homeRepository ?? HomeRepository(),
        super(const HomeState()) {
    on<HomeStarted>(_onLoad);
    on<HomeRefresh>(_onLoad);
    on<HomeCurrencyUpdated>(_onCurrencyUpdated);
  }

  final HomeRepository _homeRepository;

  void _onCurrencyUpdated(
    HomeCurrencyUpdated event,
    Emitter<HomeState> emit,
  ) {
    final code = event.currencyCode.trim();
    if (code.isEmpty) return;

    BusinessSettingsStore.instance.setCurrency(code);
    emit(
      state.copyWith(
        summary: state.summary.copyWith(currencyCode: code),
      ),
    );
  }

  Future<void> _onLoad(HomeEvent event, Emitter<HomeState> emit) async {
    emit(
      state.copyWith(
        status: HomeStatus.loading,
        clearFailureMessage: true,
      ),
    );

    try {
      final summary = await _homeRepository.loadHomeSummary();
      emit(
        state.copyWith(
          status: HomeStatus.loaded,
          summary: summary,
          clearFailureMessage: true,
        ),
      );
    } catch (error) {
      final failure = ErrorHandler.handle(error);
      emit(
        state.copyWith(
          status: HomeStatus.failure,
          failureMessage: failure.message,
        ),
      );
    }
  }
}
