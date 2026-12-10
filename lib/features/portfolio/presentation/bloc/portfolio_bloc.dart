import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import 'package:portfolio/features/portfolio/domain/entities/entities.dart';
import 'package:portfolio/features/portfolio/domain/repositories/portfolio_repository.dart';

part 'portfolio_event.dart';
part 'portfolio_state.dart';

/// Owns the site's content: asks the repository for it and exposes
/// loading / success / failure to the UI.
///
/// Fetching rules:
/// * One request at a time — a [PortfolioRequested] that arrives while one is
///   in flight (a double-tapped retry, a pull-to-refresh during the first
///   load) is dropped rather than racing it.
/// * Content that has loaded once stays on screen. A failed refresh keeps it
///   and only reports the error, so a flaky connection never blanks the page.
class PortfolioBloc extends Bloc<PortfolioEvent, PortfolioState> {
  PortfolioBloc({required this.repository}) : super(const PortfolioState()) {
    on<PortfolioRequested>(_onRequested, transformer: droppable());
  }

  final PortfolioRepository repository;

  Future<void> _onRequested(
    PortfolioRequested event,
    Emitter<PortfolioState> emit,
  ) async {
    emit(state.copyWith(status: PortfolioStatus.loading));
    try {
      final content = await repository.fetchContent();
      emit(PortfolioState(status: PortfolioStatus.success, content: content));
    } catch (error, stackTrace) {
      // Report to the BlocObserver (logged in every environment) and keep the
      // error on the state, where the UI picks a localised message by type.
      addError(error, stackTrace);
      emit(state.copyWith(status: PortfolioStatus.failure, error: error));
    }
  }
}
