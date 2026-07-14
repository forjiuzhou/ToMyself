class OutgoingMail {
  const OutgoingMail({
    required this.localMessageId,
    required this.localThreadId,
    required this.subject,
    required this.body,
    required this.createdAt,
    required this.rfcMessageId,
    required this.references,
    required this.previousAttempts,
    this.localParentMessageId,
    this.inReplyTo,
    this.remoteThreadId,
  });

  final String localMessageId;
  final String localThreadId;
  final String? localParentMessageId;
  final String subject;
  final String body;
  final DateTime createdAt;
  final String rfcMessageId;
  final String? inReplyTo;
  final List<String> references;
  final String? remoteThreadId;
  final int previousAttempts;
}

class RemoteMailIdentity {
  const RemoteMailIdentity({
    required this.messageId,
    required this.threadId,
    this.historyId,
  });

  final String messageId;
  final String threadId;
  final String? historyId;
}

abstract interface class MailSyncStore {
  Future<void> enqueueLocalMessages();

  Future<void> recoverInterruptedSends();

  Future<OutgoingMail?> nextPendingMessage({required DateTime dueBefore});

  Future<int> markSending(String localMessageId, {required DateTime at});

  Future<void> markSynced(
    String localMessageId,
    RemoteMailIdentity remote, {
    required DateTime at,
  });

  Future<void> markForRetry(
    String localMessageId, {
    required DateTime? nextAttemptAt,
    required String error,
  });

  Future<void> markFailed(String localMessageId, {required String error});
}
