import 'models.dart';

List<LetterMessage> pathToMessage(LetterThread thread, String messageId) {
  final messagesById = {
    for (final message in thread.messages) message.id: message,
  };
  final visited = <String>{};
  final path = <LetterMessage>[];
  String? currentId = messageId;

  while (currentId != null && visited.add(currentId)) {
    final message = messagesById[currentId];
    if (message == null) break;
    path.insert(0, message);
    currentId = message.parentMessageId;
  }

  return path;
}

LetterMessage? parentOf(LetterThread thread, LetterMessage message) {
  final parentId = message.parentMessageId;
  if (parentId == null) return null;
  for (final candidate in thread.messages) {
    if (candidate.id == parentId) return candidate;
  }
  return null;
}
