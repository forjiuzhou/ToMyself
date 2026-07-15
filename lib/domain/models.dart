enum MessageSyncState { localOnly, pending, sending, synced, failed }

enum MailMutationState {
  none,
  pendingTrash,
  trashing,
  trashed,
  trashFailed,
  pendingRestore,
  restoring,
  restoreFailed,
}

class LetterMessage {
  const LetterMessage({
    required this.id,
    required this.threadId,
    required this.subject,
    required this.body,
    required this.createdAt,
    required this.syncState,
    required this.rfcMessageId,
    required this.syncAttempts,
    this.mailMutationState = MailMutationState.none,
    this.mailMutationAttempts = 0,
    this.parentMessageId,
    this.remoteMessageId,
    this.nextSyncAt,
    this.lastSyncError,
    this.lastSyncAt,
    this.deletedAt,
    this.nextMailMutationAt,
    this.lastMailMutationError,
  });

  final String id;
  final String threadId;
  final String? parentMessageId;
  final String subject;
  final String body;
  final DateTime createdAt;
  final MessageSyncState syncState;
  final String rfcMessageId;
  final int syncAttempts;
  final MailMutationState mailMutationState;
  final int mailMutationAttempts;
  final String? remoteMessageId;
  final DateTime? nextSyncAt;
  final String? lastSyncError;
  final DateTime? lastSyncAt;
  final DateTime? deletedAt;
  final DateTime? nextMailMutationAt;
  final String? lastMailMutationError;

  bool get isDeleted => deletedAt != null;
}

class LetterThread {
  const LetterThread({
    required this.id,
    required this.subject,
    required this.createdAt,
    required this.updatedAt,
    required this.messages,
    this.remoteThreadId,
  });

  final String id;
  final String subject;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<LetterMessage> messages;
  final String? remoteThreadId;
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

class DeletedThreadSummary {
  const DeletedThreadSummary({
    required this.threadId,
    required this.subject,
    required this.preview,
    required this.deletedAt,
    required this.messageCount,
  });

  final String threadId;
  final String subject;
  final String preview;
  final DateTime deletedAt;
  final int messageCount;
}
