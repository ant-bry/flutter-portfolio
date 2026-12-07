import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../data/portfolio_repository.dart';
import '../../models/models.dart';

part 'portfolio_event.dart';
part 'portfolio_state.dart';

/// Owns the site's content: asks the repository for it and exposes
/// loading / success / failure to the UI.
class PortfolioBloc extends Bloc<PortfolioEvent, PortfolioState> {
  PortfolioBloc({required this.repository}) : super(const PortfolioState()) {
    on<PortfolioRequested>(_onRequested);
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
    } catch (error) {
      emit(
        PortfolioState(
          status: PortfolioStatus.failure,
          error: 'Could not load the portfolio content. ($error)',
        ),
      );
    }
  }
}
