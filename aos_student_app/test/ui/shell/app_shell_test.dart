// AOS26: a tab stays hidden until its screen is built (SD-1, ticket #3).

import 'package:aos_student_app/ui/shell/view_models/shell_viewmodel.dart';
import 'package:aos_student_app/ui/shell/widgets/app_shell.dart';
import 'package:aos_student_app/ui/shell/widgets/app_tab.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/actions.dart';
import '../../../testing/app.dart';

void main() {
  testWidgets('all 4 tabs are built, in order', (tester) async {
    await pumpStudentApp(tester, FakeServices());
    await logInAsAnu(tester);
    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(
      [for (final d in bar.destinations) (d as NavigationDestination).label],
      ['Home', 'Tests', 'Competitions', 'Progress'],
    );
  });

  testWidgets('only the built tabs show, in order, and open', (tester) async {
    final viewModel = ShellViewModel();
    addTearDown(viewModel.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: AppShell(
          viewModel: viewModel,
          screens: const {AppTab.progress: Text('Progress page'), AppTab.home: Text('Home page')},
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
