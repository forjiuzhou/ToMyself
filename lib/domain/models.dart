enum MessageSyncState { localOnly, pending, synced, failed }

class LetterMessage {
  const LetterMessage({
    required this.id,
    required this.threadId,
    required this.subject,
    required this.body,
    required this.createdAt,
    required this.syncState,
    this.parentMessageId,
    this.remoteMessageId,
  });

  final String id;
  final String threadId;
  final String? parentMessageId;
  final String subject;
  final String body;
  final DateTime createdAt;
  final MessageSyncState syncState;
  final String? remoteMessageId;
}

class LetterThread {
  const LetterThread({
    required this.id,
    required this.subject,
    required this.createdAt,
    required this.updatedAt,
    required this.messages,
  });

  final String id;
  final String subject;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<LetterMessage> messages;
}

class ThreadSummary {
  const ThreadSummary({
    required this.id,
    required this.subject,
    required this.preview,
    required this.createdAt,
    required this.updatedAt,
    required this.messageCount,
  });

  final String id;
  final String subject;
  final String preview;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int messageCount;
}

class MessageSearchResult {
  const MessageSearchResult({
    required this.threadId,
    required this.threadSubject,
    required this.messageId,
    required this.body,
    required this.createdAt,
  });

  final String threadId;
  final String threadSubject;
  final String messageId;
  final String body;
  final DateTime createdAt;
}
