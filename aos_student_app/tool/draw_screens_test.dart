// AOS26: draws the app's screens as pictures, to compare with the design
// (screen codes like L-1). Not a check: it compares nothing.
//
//   flutter test --update-goldens tool/draw_screens_test.dart
//
// The pictures go to build/screens/. Add a screen here when a ticket builds it.

import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../testing/actions.dart';
import '../testing/app.dart';
import '../testing/models/fake_tests.dart';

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
    final anu = services.api.students.first..wrongTries = 0;
    final held = services.api.testsHeld = Completer<void>();
    services.api.testsBroken = true;
    await logInAsAnu(tester);
    await draw('H-6');
    held.complete();
    await tester.pumpAndSettle();
    await draw('H-7');
    services.api.testsBroken = false;
    await reopenStudentApp(tester, services);
    await draw('H-4');
    Future<void> openTab(String label) async {
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
    }

    await openTab('Tests');
    await draw('T-2');
    anu
      ..toTake = [
        fakeToTake(1, 'Weekly 15', endsIn: Duration.zero),
        fakeToTake(2, 'Holiday practice', questions: 30, minutes: 8),
      ]
      ..finished = [
        fakeFinished(3, 'Weekly 14'),
        fakeFinished(4, 'Weekly 13', score: 44, day: '2026-12-11'),
        fakeMissed(5, 'Monthly Nov'),
      ];
    await reopenStudentApp(tester, services);
    await draw('H-1');
    await openTab('Tests');
    await draw('T-1');
    services.api.offline = true;
    await reopenStudentApp(tester, services);
    await draw('H-5');
    services.api.offline = false;
    anu.archived = true;
    await reopenStudentApp(tester, services);
    await draw('L-4');
  });
}
