// AOS26: how many new messages the bell shows.

import '../../../data/repositories/messages/messages_repository.dart';
import '../../core/view_model.dart';

class BellViewModel extends ViewModel {
  BellViewModel({required MessagesRepository messagesRepository})
    : _repository = messagesRepository {
    follow(_repository);
  }

  final MessagesRepository _repository;

  int get newCount => _repository.newCount;
}
