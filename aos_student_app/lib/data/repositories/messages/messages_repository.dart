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

  List<Message> _messages = const [];

  /// Opened on this phone, whether the server knows it yet or not.
  final Set<int> _opened = {};

  /// The login the above belong to. After Log out they are another child's, so
  /// nobody gets them.
  String? _owner;

  /// Newest first; null before the first load.
  List<Message>? get messages => _owner != null && _owner == _session.token ? _messages : null;

  Message? find(int id) => messages?.where((m) => m.id == id).firstOrNull;

  bool isNew(Message message) => !message.seen && !_opened.contains(message.id);

  int get newCount => messages?.where(isNew).length ?? 0;

  Future<Result<void>> load() async {
    final token = _session.token;
    if (token == null) return const Result.ok(null);
    final result = await _api.getMessages();
    // The child logged out while we waited: drop the answer.
    if (_session.token != token) return const Result.ok(null);
    switch (result) {
      case Ok(:final value):
        if (_owner != token) _opened.clear();
        _owner = token;
        _messages = value;
        notifyListeners();
        // Opened without internet: the academy hears it now.
        for (final m in value) {
          if (!m.seen && _opened.contains(m.id)) unawaited(_api.markMessageSeen(m.id));
        }
        return const Result.ok(null);
      case Failure(:final error):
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
