// AOS26: one list from the server: what a page finds in it, and when it asks
// again by itself.

import 'package:aos_student_app/data/repositories/loaded_list.dart';
import 'package:aos_student_app/data/services/api/api_session.dart';
import 'package:aos_student_app/domain/models/app_error.dart';
import 'package:aos_student_app/domain/models/found.dart';
import 'package:aos_student_app/domain/models/freshness.dart';
import 'package:aos_student_app/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Result<List<int>> answer;
  late int asked;
  late LoadedList<List<int>> list;
  int? change;

  setUp(() {
    answer = const Result.ok([1, 2]);
    asked = 0;
    change = null;
    list = LoadedList(
      session: ApiSession()..token = 'token-1',
      fetch: () async {
        asked += 1;
        return answer;
      },
      onChanged: () {},
      secondsToChange: (_) => change,
    );
    addTearDown(() => list.close());
  });

  Found<int> find(int n) => list.find((all) => all.where((x) => x == n).firstOrNull);

  test('here, gone, or not known yet', () async {
    expect(find(1), isA<NotKnownYet<int>>().having((f) => f.freshness, 'why', isA<Loading>()));
    await list.load();
    expect(find(1), isA<Here<int>>().having((f) => f.value, 'value', 1));
    expect(find(3), isA<Gone<int>>());
    final loading = list.load();
    expect(find(3), isA<NotKnownYet<int>>(), reason: 'it may be in the answer');
    answer = const Result.failure(NoInternet());
    await loading;
    await list.load();
    expect(find(1), isA<Here<int>>());
    expect(find(3), isA<NotKnownYet<int>>().having((f) => f.freshness, 'why', isA<Offline>()));
  });

  testWidgets('loads again when it changes, and soon after a failure', (tester) async {
    change = 60;
    await list.load();
    await tester.pump(const Duration(seconds: 59));
    expect(asked, 1);
    answer = const Result.failure(NoInternet());
    await tester.pump(const Duration(seconds: 1));
    expect(asked, 2);
    await tester.pump(const Duration(seconds: 30));
    expect(asked, 3);
    list.close();
    await tester.pump(const Duration(minutes: 5));
    expect(asked, 3);
  });
}
