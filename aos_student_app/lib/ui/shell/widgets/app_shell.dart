// AOS26: the app after login: the open tab and the tab bar (SD-1).
//
// A tab shows only once it has a screen in [screens], so families never meet
// an empty one. Build a tab by adding its screen in auth_gate.dart.

import 'package:material_ui/material_ui.dart';

import '../view_models/shell_viewmodel.dart';
import 'app_tab.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.viewModel, required this.screens});

  final ShellViewModel viewModel;
  final Map<AppTab, Widget> screens;

  @override
  Widget build(BuildContext context) {
    final tabs = AppTab.values.where(screens.containsKey).toList();
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) => Scaffold(
        body: IndexedStack(
          index: viewModel.tabIndex,
          children: [for (final tab in tabs) screens[tab]!],
        ),
        // Material's bar needs 2 tabs or more; one tab alone needs no bar.
        bottomNavigationBar: tabs.length < 2
            ? null
            // "Competitions" needs a tab of 82 at its normal size.
            : MediaQuery.withClampedTextScaling(
                maxScaleFactor: (MediaQuery.widthOf(context) / 4 / 82).clamp(0.9, 1.3),
                child: NavigationBar(
                  key: const Key('bottom-tabs'),
                  selectedIndex: viewModel.tabIndex,
                  onDestinationSelected: viewModel.selectTab,
                  destinations: [
                    for (final tab in tabs)
                      NavigationDestination(
                        icon: Icon(tab.icon),
                        selectedIcon: Icon(tab.selectedIcon),
                        label: tab.label,
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}
