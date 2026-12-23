// AOS26: the student's Competitions, for the Competitions tab and Home. Both
// read this one copy. It asks again by itself when a Slot opens or closes, by
// the server's clock, so a wrong clock on the phone changes nothing.

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/models/student_competition.dart';
import '../../../utils/one_load.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../../services/api/api_session.dart';

class CompetitionsRepository extends ChangeNotifier {
  CompetitionsRepository({required ApiClient apiClient})
    : _api = apiClient,
      _session = apiClient.session;

  final ApiClient _api;
  final ApiSession _session;

  List<StudentCompetition>? _competitions;
  Exception? _problem;

  /// The login the above belong to. After Log out they are another child's, so
  /// nobody gets them.
  String? _owner;
  bool get _mine => _owner != null && _owner == _session.token;

  /// The newest exam day first; null before the first load.
  List<StudentCompetition>? get competitions => _mine ? _competitions : null;

  /// Why the last load failed, or null if it worked.
  Exception? get problem => _mine ? _problem : null;

  final _loading = OneLoad();

  Future<Result<void>> load() {
    final token = _session.token;
    if (token == null) return Future.value(const Result.ok(null));
    return _loading.run(token, _load);
  }

  /// Rings when the next Slot opens or closes.
  Timer? _change;

  Future<Result<void>> _load(String token) async {
    if (_owner != token) {
      _owner = token;
      _competitions = null;
      _problem = null;
      _change?.cancel();
    }
    final result = await _api.getCompetitions();
    // The child logged out while we waited: drop the answer.
    if (_disposed || _session.token != token) return const Result.ok(null);
    switch (result) {
      case Ok(:final value):
        _competitions = value;
        _problem = null;
        final changes = [for (final e in value) ?e.secondsToChange]..sort();
        _change?.cancel();
        if (changes.isNotEmpty) _askAgainAfter(Duration(seconds: changes.first));
      case Failure(:final error):
        _problem = error;
        // A Slot may open meanwhile, so don't wait for the family to pull down.
        if (_competitions?.any((c) => c.secondsToChange != null) ?? false) {
          _askAgainAfter(const Duration(seconds: 30));
        }
    }
    notifyListeners();
    return result;
  }

  void _askAgainAfter(Duration wait) {
    _change?.cancel();
    _change = Timer(wait, load);
  }

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    _change?.cancel();
    super.dispose();
  }
}
