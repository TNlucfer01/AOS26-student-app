// AOS26: the app after login: the open tab and the tab bar (SD-1).
//
// A tab shows only once it has a screen in [screens], so families never meet
// an empty one. Build a tab by adding its screen in auth_gate.dart.

import 'package:material_ui/material_ui.dart';

/// The 4 tabs (SD-1), in order.
enum AppTab {
  home('Home', Icons.home_outlined, Icons.home),
  tests('Tests', Icons.assignment_outlined, Icons.assignment),
  competitions('Competitions', Icons.emoji_events_outlined, Icons.emoji_events),
  progress('Progress', Icons.show_chart, Icons.show_chart);

  const AppTab(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.screens});

  final Map<AppTab, Widget> screens;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _open = 0;

  @override
  Widget build(BuildContext context) {
    final tabs = AppTab.values.where(widget.screens.containsKey).toList();
    return Scaffold(
      body: IndexedStack(index: _open, children: [for (final tab in tabs) widget.screens[tab]!]),
      // Material's bar needs 2 tabs or more; one tab alone needs no bar.
      bottomNavigationBar: tabs.length < 2
          ? null
          : NavigationBar(
              selectedIndex: _open,
              onDestinationSelected: (index) => setState(() => _open = index),
              destinations: [
                for (final tab in tabs)
                  NavigationDestination(
                    icon: Icon(tab.icon),
                    selectedIcon: Icon(tab.selectedIcon),
                    label: tab.label,
                  ),
              ],
            ),
    );
  }
}
