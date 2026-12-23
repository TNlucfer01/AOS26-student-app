// AOS26: the app compares its own version with the server's newest one, so the
// one in the code must be the one that is built.

import 'dart:io';

import 'package:aos_student_app/config/environment.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Environment.appVersion is the version in pubspec.yaml', () {
    final version = RegExp(r'^version: (\d+\.\d+\.\d+)', multiLine: true);
    expect(
      Environment.appVersion,
      version.firstMatch(File('pubspec.yaml').readAsStringSync())!.group(1),
    );
  });
}
