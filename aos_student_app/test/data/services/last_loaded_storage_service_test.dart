// AOS26: the saved copy is only for the login that saved it.

import 'package:aos_student_app/data/services/last_loaded_storage_service.dart';
import 'package:aos_student_app/domain/models/student_tests.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../testing/fakes/services/fake_last_loaded_storage_service.dart';

void main() {
  final storage = FakeLastLoadedStorageService();

  test('a copy saved by one login is not given to another', () async {
    final tests = StudentTests.fromJson({
      'student': {
        'id': 1,
        'name': 'Anu Kumar',
        'rollNumber': 'AB10042',
        'level': 2,
        'levelName': 'Level 2',
        'academyName': 'Sri Abacus Academy',
        'academyPhone': '9876543210',
        'academyWhatsapp': '9000012345',
      },
      'toTake': <dynamic>[],
      'finished': <dynamic>[],
      'levels': <dynamic>[],
    });
    await storage.write('token-1', LastLoaded(tests: tests, at: DateTime.now()));
    expect((await storage.read('token-1'))?.tests.student.name, 'Anu Kumar');
    expect(await storage.read('token-2'), isNull);
  });

  test('a copy that cannot be read counts as none', () async {
    storage.text = '{"token":"token-1","tests":{}}';
    expect(await storage.read('token-1'), isNull);
  });
}
