// AOS26: every screen takes its look from the shared theme, so a change to
// the theme reaches every page.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The files outside lib/ui/core that match [pattern].
List<String> offenders(RegExp pattern) => [
  for (final f in Directory('lib/ui').listSync(recursive: true).whereType<File>())
    if (!f.path.replaceAll(r'\', '/').contains('lib/ui/core/') &&
        pattern.hasMatch(f.readAsStringSync()))
      f.path,
];

void main() {
  test('screens use colour roles, never a raw colour', () {
    expect(offenders(RegExp(r'Color\(0x|(?<![A-Za-z])Colors\.(?!transparent)[a-z]')), isEmpty);
  });

  test('screens use AppText styles, never a raw font size', () {
    expect(offenders(RegExp(r'fontSize:')), isEmpty);
  });
}
