// AOS26: what every view model is built on. It remembers what it follows and
// the commands it has, and lets go of all of them when its page closes.

import 'package:flutter/foundation.dart';

import '../../utils/command.dart';
import '../../utils/quiet_notifier.dart';

abstract class ViewModel extends QuietNotifier {
  final List<VoidCallback> _letGo = [];

  /// Runs [onChange] at every change of [source]; without it the page is drawn
  /// again.
  @protected
  void follow(Listenable source, [VoidCallback? onChange]) {
    final listener = onChange ?? notifyListeners;
    source.addListener(listener);
    _letGo.add(() => source.removeListener(listener));
  }

  /// A command of this view model. Its changes draw the page again, so a page
  /// listens to its view model only.
  @protected
  C command<C extends Command<Object?>>(C command) {
    command.addListener(notifyListeners);
    _letGo.add(command.dispose);
    return command;
  }

  @override
  void dispose() {
    for (final letGo in _letGo) {
      letGo();
    }
    super.dispose();
  }
}
