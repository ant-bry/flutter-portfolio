import 'package:flutter/material.dart';
import 'package:portfolio/core/l10n/l10n.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens [url] in the browser / mail client, surfacing a snackbar on failure
/// instead of throwing.
Future<void> openUrl(BuildContext context, String url) async {
  // Resolve everything context-dependent before the await.
  final messenger = ScaffoldMessenger.maybeOf(context);
  final failureMessage = context.l10n.couldNotOpenUrl(url);
  try {
    final ok = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!ok) throw Exception('launchUrl returned false');
  } catch (_) {
    messenger?.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        width: 380,
        content: Text(failureMessage),
      ),
    );
  }
}
