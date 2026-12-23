// AOS26: the list of messages (M-1, M-3).

import 'package:flutter/foundation.dart';

import '../../../data/repositories/messages/messages_repository.dart';
import '../../../data/services/api/api_exception.dart';
import '../../../domain/models/message.dart';
import '../../../utils/command.dart';

class MessagesViewModel extends ChangeNotifier {
  MessagesViewModel({required MessagesRepository messagesRepository})
    : _repository = messagesRepository {
    load = Command0<void>(_repository.load)..execute();
    _repository.addListener(notifyListeners);
  }

  final MessagesRepository _repository;

  late final Command0<void> load;

  /// Newest first; null before the first load.
  List<Message>? get messages => _repository.messages;

  /// The last load failed, so there may be newer ones.
  bool get failed => _repository.problem != null;

  /// It failed because the server can't be reached.
  bool get offline => switch (_repository.problem) {
    ApiException(code: ApiErrorCodes.offline) => true,
    _ => false,
  };

  bool isNew(Message message) => _repository.isNew(message);

  @override
  void dispose() {
    _repository.removeListener(notifyListeners);
    load.dispose();
    super.dispose();
  }
}
