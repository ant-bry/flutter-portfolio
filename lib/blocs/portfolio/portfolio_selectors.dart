import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/models.dart';
import 'portfolio_bloc.dart';

extension PortfolioSelectors on BuildContext {
  /// Watches one slice of the loaded content, rebuilding only when that slice
  /// changes — the section widgets' single point of contact with the bloc.
  ///
  /// Safe to call from anything the page renders in
  /// [PortfolioStatus.success]; the content is guaranteed non-null there.
  T selectContent<T>(T Function(PortfolioContent content) selector) =>
      select<PortfolioBloc, T>((bloc) => selector(bloc.state.content!));

  /// The whole profile, for widgets that need several fields at once.
  Profile selectProfile() => selectContent((content) => content.profile);
}
