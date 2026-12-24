// AOS26: the list of messages (M-1, M-3), newest first.

import '../../../data/repositories/messages/messages_repository.dart';
import '../../../domain/models/message.dart';
import '../../core/loaded_viewmodel.dart';

class MessagesViewModel extends LoadedViewModel<List<Message>> {
  MessagesViewModel({required MessagesRepository messagesRepository})
    : _repository = messagesRepository,
      super(messagesRepository, messagesRepository.list);

  final MessagesRepository _repository;

  bool isNew(Message message) => _repository.isNew(message);
}
