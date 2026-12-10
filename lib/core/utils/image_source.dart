import 'package:flutter/widgets.dart';

/// Whether [source] is an `http(s)://` URL rather than a bundled asset path.
bool isNetworkImage(String source) {
  final scheme = Uri.tryParse(source)?.scheme;
  return scheme == 'http' || scheme == 'https';
}

/// A [NetworkImage] for URLs from the API, an [AssetImage] for bundled paths
/// such as `assets/images/avatar.jpg` — so content can point at either.
///
/// On Flutter web, network images are fetched by the browser, so the server
/// hosting them must allow cross-origin requests (CORS).
ImageProvider imageProviderFor(String source) =>
    isNetworkImage(source) ? NetworkImage(source) : AssetImage(source);
