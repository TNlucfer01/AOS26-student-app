// AOS26: tells its listeners about answers that may come late. Once closed it
// stays quiet, where a plain ChangeNotifier would throw.

import 'package:flutter/foundation.dart';

class QuietNotifier extends ChangeNotifier {
  /// The page or the app that used it is gone.
  bool get closed => _closed;
  bool _closed = false;

  @override
  void notifyListeners() {
    if (!_closed) super.notifyListeners();
  }

  @override
  void dispose() {
    _closed = true;
    super.dispose();
  }
}
