part of 'portfolio_bloc.dart';

enum PortfolioStatus { initial, loading, success, failure }

final class PortfolioState extends Equatable {
  const PortfolioState({
    this.status = PortfolioStatus.initial,
    this.content,
    this.error,
  });

  final PortfolioStatus status;

  /// Non-null whenever [status] is [PortfolioStatus.success].
  final PortfolioContent? content;
  final String? error;

  bool get isLoading =>
      status == PortfolioStatus.initial || status == PortfolioStatus.loading;

  PortfolioState copyWith({
    PortfolioStatus? status,
    PortfolioContent? content,
    String? error,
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
