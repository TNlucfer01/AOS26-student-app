// AOS26: a list from the server, kept for the login that asked for it. Tests,
// Competitions, Messages and each test review have one and only say what to fetch.

import 'dart:async';
import 'dart:math';

import '../../domain/models/app_error.dart';
import '../../domain/models/found.dart';
import '../../domain/models/freshness.dart';
import '../../utils/dates.dart';
import '../../utils/result.dart';
import '../services/api/api_session.dart';

class LoadedList<T> {
  LoadedList({
    required this._session,
    required this._fetch,
    required this._onChanged,
    this._onNewLogin,
    this._onAnswer,
    this._secondsToChange,
  });

  final ApiSession _session;
  final Future<Result<T>> Function() _fetch;
  final void Function() _onChanged;

  /// Before the first load of a login. What it gives shows until the server
  /// answers, such as the phone's own copy.
  final Future<({T value, DateTime at})?> Function(String token)? _onNewLogin;

  /// The server answered and the same child is still logged in. Runs before
  /// [_onChanged], when [value] is the new one already.
  final void Function(Result<T> answer)? _onAnswer;

  /// How long until the server's answer changes by itself, or null when it
  /// doesn't. The list then loads again, whatever page is open.
  final int? Function(T value)? _secondsToChange;
  Timer? _change;

  /// After a failure something may change meanwhile, so don't wait for the
  /// family to pull down.
  static const _afterFailure = Duration(seconds: 30);

  T? _value;
  DateTime? _loadedAt;
  AppError? _problem;
  bool _refreshing = false;

  /// The login the above belong to. After Log out they are another child's, so
  /// nobody gets them.
  String? _owner;
  bool get _mine => _owner != null && _owner == _session.token;

  /// Null before the first load.
  T? get value => _mine ? _value : null;

  /// When [value] came from the server.
  DateTime? get loadedAt => _mine ? _loadedAt : null;

  /// The server has been asked and hasn't answered yet.
  bool get refreshing => _mine && _refreshing;

  Freshness get freshness {
    final problem = _mine ? _problem : null;
    if (value == null && (problem == null || _refreshing)) return const Loading();
    if (problem != null) return whyNotLoaded(problem);
    // A load that follows another within a minute doesn't count.
    final old = phoneNow().difference(_loadedAt!) >= const Duration(minutes: 1);
    return _refreshing && old ? const MayBeOld() : const Fresh();
  }

  /// Looks for one thing in [value]. Only the newest list can say it is gone.
  Found<E> find<E>(E? Function(T value) pick) {
    if (value case final value?) {
      if (pick(value) case final found?) return Here(found);
    }
    if (refreshing) return const NotKnownYet(Loading());
    return freshness is Fresh ? const Gone() : NotKnownYet(freshness);
  }

  Future<Result<void>>? _running;
  String? _runningFor;

  /// Asks the server. Several pages may ask at once: one call answers them all,
  /// so an older answer never replaces a newer one.
  Future<Result<void>> load() {
    final token = _session.token;
    if (token == null || _closed) return Future.value(const Result.ok(null));
    final running = _running;
    if (running != null && _runningFor == token) return running;
    _runningFor = token;
    late final Future<Result<void>> mine;
    mine = _load(token).whenComplete(() {
      if (identical(_running, mine)) _running = null;
    });
    return _running = mine;
  }

  /// Loads after something changed. A load already on its way may have left
  /// before the change, so it goes after that one.
  Future<void> reload() async {
    await _running;
    await load();
  }

  Future<Result<void>> _load(String token) async {
    _refreshing = true;
    await null; // the page that asks may still be being built
    if (_owner != token) {
      final first = await _onNewLogin?.call(token);
      if (_gone(token)) return const Result.ok(null);
      _change?.cancel();
      _owner = token;
      _value = first?.value;
      _loadedAt = first?.at;
      _problem = null;
    }
    _onChanged();
    if (_gone(token)) return const Result.ok(null);
    final answer = await _fetch();
    // The child logged out while we waited: drop the answer.
    if (_gone(token)) return const Result.ok(null);
    _refreshing = false;
    switch (answer) {
      case Ok(:final value):
        _value = value;
        _loadedAt = phoneNow();
        _problem = null;
      case Failure(:final error):
        _problem = error;
    }
    _waitForChange(failed: answer is Failure);
    _onAnswer?.call(answer);
    _onChanged();
    return answer;
  }

  void _waitForChange({required bool failed}) {
    _change?.cancel();
    final seconds = switch (value) {
      final value? => _secondsToChange?.call(value),
      null => null,
    };
    if (seconds == null) return;
    _change = Timer(failed ? _afterFailure : Duration(seconds: max(1, seconds)), load);
  }

  bool _gone(String token) => _closed || _session.token != token;

  /// The app closed: an answer still on its way is dropped.
  void close() {
    _closed = true;
    _change?.cancel();
  }

  bool _closed = false;
}
