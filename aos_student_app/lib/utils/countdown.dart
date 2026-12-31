// AOS26: counts down from the server's seconds. A phone's timer stops while it
// sleeps and the phone's clock doesn't, so the one that says more counts:
// sleeping or setting the clock back gives no extra time.

import 'dart:async';
import 'dart:math';

import 'dates.dart';

class Countdown {
  /// [since] is when the server said [_from]; now, if it isn't given.
  Countdown(this._from, {DateTime? since, required this._onTick, required this._onEnd})
    : _since = since ?? phoneNow() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => check());
  }

  final int _from;
  final DateTime _since;

  /// Every second, for the page to draw.
  final void Function() _onTick;

  /// Once, at 0.
  final void Function() _onEnd;

  late final Timer _timer;
  int? _stoppedAt;

  /// Never below 0. After [stop] it stays as it was.
  int get secondsLeft =>
      _stoppedAt ?? max(0, _from - max(_timer.tick, phoneNow().difference(_since).inSeconds));

  /// Looks at the clock now, also between two ticks: the phone may have just
  /// woken up.
  void check() {
    if (_stoppedAt != null) return;
    if (secondsLeft == 0) {
      stop();
      _onEnd();
    }
    _onTick();
  }

  /// It counted every second itself. When false at 0, the phone slept or its
  /// clock was moved, and only the server knows which.
  bool get counted => _timer.tick >= _from;

  void stop() {
    _stoppedAt ??= secondsLeft;
    _timer.cancel();
  }
}
