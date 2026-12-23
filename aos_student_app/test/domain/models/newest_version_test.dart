// AOS26: which version is newer.

import 'package:aos_student_app/domain/models/newest_version.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  bool newer(String newest, String installed) =>
      NewestVersion(version: newest, downloadUrl: Uri()).isNewerThan(installed);

  test('compares the numbers, not the letters', () {
    expect(newer('1.10.0', '1.9.0'), isTrue);
    expect(newer('2.0.0', '1.9.9'), isTrue);
    expect(newer('1.2.1', '1.2.0'), isTrue);
    expect(newer('1.2.0', '1.2.0'), isFalse);
    expect(newer('1.9.9', '2.0.0'), isFalse);
    expect(newer('1.2.0', '1.2.1'), isFalse);
  });

  test('a mistyped version on the server tells nobody to download', () {
    for (final typo in ['', 'v2', '2.0', 'newest']) {
      expect(newer(typo, '1.0.0'), isFalse, reason: typo);
    }
  });
}
