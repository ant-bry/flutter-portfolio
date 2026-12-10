import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:portfolio/app/router/app_router.dart';
import 'package:portfolio/core/l10n/l10n.dart';
import 'package:portfolio/core/theme/app_theme.dart';

/// Shown for any path the router doesn't recognise.
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key, required this.location});

  /// The path that didn't match, e.g. `/blog`.
  final String location;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.explore_off_rounded,
                size: 40,
                color: context.colors.primary,
              ),
              const SizedBox(height: 16),
              Text(l10n.notFoundTitle, style: context.text.headlineSmall),
              const SizedBox(height: 8),
              Text(
                l10n.notFoundMessage(location),
                textAlign: TextAlign.center,
                style: context.text.bodyLarge,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => context.go(AppRoutes.home),
                icon: const Icon(Icons.home_rounded, size: 18),
                label: Text(l10n.notFoundBackHome),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
