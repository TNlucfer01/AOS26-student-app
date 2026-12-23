// AOS26: the app shell after login: which tab is open.

import 'package:flutter/foundation.dart';

class ShellViewModel extends ChangeNotifier {
  int _tabIndex = 0;

  /// The open tab, counted among the tabs that show.
  int get tabIndex => _tabIndex;

  void selectTab(int index) {
    if (index == _tabIndex) return;
    _tabIndex = index;
    notifyListeners();
  }
}
