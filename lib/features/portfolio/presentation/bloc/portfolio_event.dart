part of 'portfolio_bloc.dart';

sealed class PortfolioEvent extends Equatable {
  const PortfolioEvent();

  @override
  List<Object?> get props => [];
}

/// Load (or reload) the site's content. Dispatched once on startup, by the
/// retry buttons, and by pull-to-refresh. Ignored while a load is in flight.
final class PortfolioRequested extends PortfolioEvent {
  const PortfolioRequested();
}
