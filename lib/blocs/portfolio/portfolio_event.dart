part of 'portfolio_bloc.dart';

sealed class PortfolioEvent extends Equatable {
  const PortfolioEvent();

  @override
  List<Object?> get props => [];
}

/// Load (or reload) the site's content. Dispatched once on startup, and again
/// by the retry button if loading failed.
final class PortfolioRequested extends PortfolioEvent {
  const PortfolioRequested();
}
