// AOS26: the note above a page that may be old, in all six cases.

import 'package:aos_student_app/domain/models/freshness.dart';
import 'package:aos_student_app/ui/core/loaded_viewmodel.dart';
import 'package:aos_student_app/ui/core/ui/old_note.dart';
import 'package:aos_student_app/data/repositories/loaded_list.dart';
import 'package:aos_student_app/data/services/api/api_session.dart';
import 'package:aos_student_app/utils/dates.dart';
import 'package:aos_student_app/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Page extends LoadedViewModel<int> {
  _Page(this.freshness, this.loadedAt)
    : super(
        ChangeNotifier(),
        LoadedList(session: ApiSession(), fetch: () async => const Result.ok(1), onChanged: () {}),
      );

  @override
  final Freshness freshness;
  @override
  final DateTime? loadedAt;
}

void main() {
  final noon = DateTime.utc(2026, 12, 24, 6, 30);
  const may = 'There may be newer messages.';

  for (final (freshness, words) in const [
    (Loading(), null),
    (Fresh(), null),
    (MayBeOld(), 'Getting the latest. Last updated 2 hours ago. $may'),
    (Offline(), "No internet. Last updated 2 hours ago. $may"),
    (LoadFailed(), "This page did not update. Last updated 2 hours ago. $may"),
    (Shut('The login is paused.'), 'The login is paused.'),
  ]) {
    testWidgets('${freshness.runtimeType}', (tester) async {
      phoneNow = () => noon.add(const Duration(hours: 2));
      addTearDown(() => phoneNow = DateTime.now);
      final page = _Page(freshness, noon);
      addTearDown(page.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: OldNote(page, mayDiffer: may)),
        ),
      );
      if (words == null) {
        expect(find.byType(Text), findsNothing);
      } else {
        expect(find.text(words), findsOneWidget);
      }
      expect(
        find.byKey(const Key('load-retry')),
        freshness is LoadFailed ? findsOneWidget : findsNothing,
      );
    });
  }
}
