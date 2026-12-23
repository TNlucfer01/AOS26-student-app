// AOS26: the 4 bottom tabs (SD-1), in order.

import 'package:material_ui/material_ui.dart';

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
