// AOS26: draws the app's screens as pictures, to compare with the design
// (screen codes like L-1). Not a check: it compares nothing.
//
//   flutter test --update-goldens tool/draw_screens_test.dart
//
// The pictures go to build/screens/. Add a screen here when a ticket builds it.

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../testing/actions.dart';
import '../testing/app.dart';

/// Tests draw boxes for letters unless the real fonts are loaded.
Future<void> _loadFonts() async {
  Future<ByteData> read(String path) async => ByteData.sublistView(await File(path).readAsBytes());

  final inter = FontLoader('Inter');
  for (final weight in [400, 500, 600, 700]) {
    inter.addFont(read('assets/fonts/Inter-$weight.ttf'));
  }
  await inter.load();

  final flutter = Platform.environment['FLUTTER_ROOT'];
  final icons = File('$flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  await (FontLoader('MaterialIcons')..addFont(read(icons.path))).load();
}

void main() {
  testWidgets('draw every screen', (tester) async {
    await tester.runAsync(_loadFonts);
    // The design's phone size.
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    Future<void> draw(String code) =>
        expectLater(find.byType(MaterialApp), matchesGoldenFile('../build/screens/$code.png'));

    final services = FakeServices();
    await pumpStudentApp(tester, services);
    await draw('L-1');
    await logIn(tester, 'AB10042', 'not it');
    await draw('L-2');
    for (var i = 0; i < 4; i++) {
      await logIn(tester, 'AB10042', 'not it');
    }
    await draw('L-3');
    services.api.students.first.wrongTries = 0;
    await logInAsAnu(tester);
    await draw('Home');
    services.api.students.first.archived = true;
    await reopenStudentApp(tester, services);
    await draw('L-4');
  });
}
