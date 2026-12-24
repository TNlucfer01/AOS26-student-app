// AOS26: the family's messages, for the bell and the Messages page. Both read
// this one copy, so the count drops as soon as a message is opened.

import 'dart:async';

import '../../../domain/models/found.dart';
import '../../../domain/models/message.dart';
import '../../../utils/quiet_notifier.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../loaded_list.dart';

class MessagesRepository extends QuietNotifier {
  MessagesRepository({required ApiClient apiClient}) : _api = apiClient;

  final ApiClient _api;

  late final LoadedList<List<Message>> list = LoadedList(
    session: _api.session,
    onNewLogin: (_) async {
      _opened.clear();
      return null;
    },
    fetch: _api.getMessages,
    onAnswer: (answer) {
      if (answer is! Ok<List<Message>>) return;
      // Opened without internet: the academy hears it now.
      for (final m in answer.value) {
        if (!m.seen && _opened.contains(m.id)) unawaited(_api.markMessageSeen(m.id));
      }
    },
    onChanged: notifyListeners,
  );

  /// Opened on this phone, whether the server knows it yet or not.
  final Set<int> _opened = {};

  /// Newest first; null before the first load.
  List<Message>? get messages => list.value;

  Found<Message> find(int id) => list.find((all) => all.where((m) => m.id == id).firstOrNull);

  bool isNew(Message message) => !message.seen && !_opened.contains(message.id);

  int get newCount => messages?.where(isNew).length ?? 0;

  /// The family reads [message], so the academy sees Seen.
  Future<void> open(Message message) async {
    if (!isNew(message)) return;
    _opened.add(message.id);
    notifyListeners();
    await _api.markMessageSeen(message.id);
  }

  @override
  void dispose() {
    list.close();
    super.dispose();
  }
}
