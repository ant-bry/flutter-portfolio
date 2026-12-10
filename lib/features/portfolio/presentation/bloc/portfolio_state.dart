part of 'portfolio_bloc.dart';

enum PortfolioStatus { initial, loading, success, failure }

final class PortfolioState extends Equatable {
  const PortfolioState({
    this.status = PortfolioStatus.initial,
    this.content,
    this.error,
  });

  final PortfolioStatus status;

  /// The most recently loaded content. Non-null whenever [status] is
  /// [PortfolioStatus.success], and kept through later refreshes — including
  /// failed ones — so the page never blanks once it has rendered.
  final PortfolioContent? content;

  /// Why the last load failed: usually an `ApiException`, which the UI maps to
  /// a localised message. Cleared when the next load starts.
  final Object? error;

  /// Nothing to show yet (first load in progress).
  bool get isLoading =>
      content == null &&
      (status == PortfolioStatus.initial || status == PortfolioStatus.loading);

  /// Reloading while the previous content stays on screen.
  bool get isRefreshing => content != null && status == PortfolioStatus.loading;

  /// Content couldn't be loaded and there's nothing to fall back on.
  bool get hasFailedWithoutContent =>
      content == null && status == PortfolioStatus.failure;

  /// [error] is reset unless passed — a new load starts with a clean slate.
  PortfolioState copyWith({
    PortfolioStatus? status,
    PortfolioContent? content,
    Object? error,
  }) {
    return PortfolioState(
      status: status ?? this.status,
      content: content ?? this.content,
      error: error,
    );
  }

  @override
  List<Object?> get props => [status, content, error];
}
