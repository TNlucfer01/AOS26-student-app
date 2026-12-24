// AOS26: the saved copy is only for the login that saved it.

import 'package:aos_student_app/data/services/last_loaded_storage_service.dart';
import 'package:aos_student_app/domain/models/student_tests.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../testing/fakes/services/fake_text_store.dart';

void main() {
  late FakeTextStore store;
  setUp(() => store = FakeTextStore());

  /// As after closing and opening the app.
  LastLoadedStorageService open() => LastLoadedStorageService(store);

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

  test('a copy saved by one login is not given to another', () async {
    final storage = open();
    await storage.read('token-1');
    await storage.write('token-1', LastLoaded(tests: tests, at: DateTime.now()));
    expect((await open().read('token-1'))?.tests.student.name, 'Anu Kumar');
    expect(await open().read('token-2'), isNull);
  });

  test('a copy that cannot be read counts as none', () async {
    store.texts[LastLoadedStorageService.name] = '{"token":"token-1","tests":{}}';
    expect(await open().read('token-1'), isNull);
  });

  test('a save that comes after Log out does not bring the copy back', () async {
    final storage = open();
    await storage.read('token-1');
    final saving = storage.write('token-1', LastLoaded(tests: tests, at: DateTime.now()));
    await storage.clear();
    await saving;
    await storage.write('token-1', LastLoaded(tests: tests, at: DateTime.now()));
    expect(store.lastLoaded, isNull);
  });
}
