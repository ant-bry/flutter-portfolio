import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

extension TestSurface on WidgetTester {
  /// A desktop-sized surface so the wide layout branch is exercised. Reset
  /// automatically when the test ends.
  void useDesktopSurface() {
    view.physicalSize = const Size(1440, 2400);
    view.devicePixelRatio = 1.0;
    addTearDown(view.reset);
  }
}
