// AOS26: a tab stays hidden until its screen is built (SD-1, ticket #3).

import 'package:aos_student_app/ui/shell/widgets/app_shell.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/app.dart';

void main() {
  testWidgets('for now only Home is built, so there is no tab bar', (tester) async {
    await FakePhone().openApp(tester);
    await logInAsAnu(tester);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('only the built tabs show, in order, and open', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: AppShell(
          screens: {AppTab.progress: Text('Progress page'), AppTab.home: Text('Home page')},
        ),
      ),
    );
    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(
      [for (final d in bar.destinations) (d as NavigationDestination).label],
      ['Home', 'Progress'],
    );
    expect(find.text('Home page'), findsOneWidget);
    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Progress page'), findsOneWidget);
    expect(find.text('Home page'), findsNothing);
  });
}
