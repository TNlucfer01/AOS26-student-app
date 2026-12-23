// AOS26: how many new messages the bell shows.

import 'package:flutter/foundation.dart';

import '../../../data/repositories/messages/messages_repository.dart';

class BellViewModel extends ChangeNotifier {
  BellViewModel({required MessagesRepository messagesRepository})
    : _repository = messagesRepository {
    _repository.addListener(notifyListeners);
  }

  final MessagesRepository _repository;

  int get newCount => _repository.newCount;

  @override
  void dispose() {
    _repository.removeListener(notifyListeners);
    super.dispose();
  }
}
