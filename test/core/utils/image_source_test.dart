import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/core/utils/image_source.dart';

void main() {
  test('URLs load from the network, paths from the bundle', () {
    expect(
      imageProviderFor('https://cdn.example.com/me.jpg'),
      isA<NetworkImage>(),
    );
    expect(
      imageProviderFor('http://localhost:3000/me.jpg'),
      isA<NetworkImage>(),
    );
    expect(imageProviderFor('assets/images/me.jpg'), isA<AssetImage>());
  });
}
