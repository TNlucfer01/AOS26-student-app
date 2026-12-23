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

  test('reads a version however it was typed on the server', () {
    for (final typed in ['1.2.0+7', 'v1.2.0', '1.2', ' 1.2.0 ']) {
      expect(newer(typed, '1.1.9'), isTrue, reason: typed);
      expect(newer(typed, '1.2.0'), isFalse, reason: typed);
    }
  });

  test('an answer that is not ours is not "nothing new"', () {
    expect(NewestVersion.fromJson({'newest': null}), isNull);
    expect(() => NewestVersion.fromJson({}), throwsFormatException); // a Wi-Fi login page
  });

  test('a mistyped version on the server tells nobody to download', () {
    for (final typo in ['', '2', '2,0,0', 'newest']) {
      expect(newer(typo, '1.0.0'), isFalse, reason: typo);
    }
  });
}
