// AOS26: the family's messages, for the bell and the Messages page. Both read
// this one copy, so the count drops as soon as a message is opened.

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/models/message.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../../services/api/api_session.dart';

class MessagesRepository extends ChangeNotifier {
  MessagesRepository({required ApiClient apiClient})
    : _api = apiClient,
      _session = apiClient.session;

  final ApiClient _api;
  final ApiSession _session;

  List<Message>? _messages;
  Exception? _problem;

  /// Opened on this phone, whether the server knows it yet or not.
  final Set<int> _opened = {};

  /// The login the above belong to. After Log out they are another child's, so
  /// nobody gets them.
  String? _owner;

  /// Newest first; null before the first load.
  List<Message>? get messages => _mine ? _messages : null;
  bool get _mine => _owner != null && _owner == _session.token;

  /// Why the last load failed, or null if it worked.
  Exception? get problem => _mine ? _problem : null;

  Message? find(int id) => messages?.where((m) => m.id == id).firstOrNull;

  bool isNew(Message message) => !message.seen && !_opened.contains(message.id);

  int get newCount => messages?.where(isNew).length ?? 0;

  Future<Result<void>>? _loading;
  String? _loadingFor;

  /// Asks the server. Home and Messages may both ask at once: one call
  /// answers both, so an older answer never replaces a newer one.
  Future<Result<void>> load() {
    final token = _session.token;
    if (token == null) return Future.value(const Result.ok(null));
    final running = _loading;
    if (running != null && _loadingFor == token) return running;
    _loadingFor = token;
    late final Future<Result<void>> mine;
    mine = _load(token).whenComplete(() {
      if (identical(_loading, mine)) _loading = null;
    });
    return _loading = mine;
  }

  Future<Result<void>> _load(String token) async {
    if (_owner != token) {
      _owner = token;
      _messages = null;
      _problem = null;
      _opened.clear();
    }
    final result = await _api.getMessages();
    // The child logged out while we waited: drop the answer.
    if (_session.token != token) return const Result.ok(null);
    switch (result) {
      case Ok(:final value):
        _messages = value;
        _problem = null;
        notifyListeners();
        // Opened without internet: the academy hears it now.
        for (final m in value) {
          if (!m.seen && _opened.contains(m.id)) unawaited(_api.markMessageSeen(m.id));
        }
        return const Result.ok(null);
      case Failure(:final error):
        _problem = error;
        notifyListeners();
        return Result.failure(error);
    }
  }

  /// The family reads [message], so the academy sees Seen.
  Future<void> open(Message message) async {
    if (!isNew(message)) return;
    _opened.add(message.id);
    notifyListeners();
    await _api.markMessageSeen(message.id);
  }

  bool _disposed = false;

  /// A call may still be on its way when the app closes.
  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
