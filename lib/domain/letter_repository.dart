import 'models.dart';

abstract interface class LetterRepository {
  Stream<List<ThreadSummary>> watchThreads();

  Stream<LetterThread?> watchThread(String threadId);

  Stream<List<DeletedThreadSummary>> watchDeletedThreads();

  Future<String> write({required String subject, required String body});

  Future<String> reply({
    required String threadId,
    required String parentMessageId,
    required String body,
  });

  Future<String?> loadDraft({
    required String threadId,
    required String parentMessageId,
  });

  Future<void> saveDraft({
    required String threadId,
    required String parentMessageId,
    required String body,
  });

  Future<void> deleteDraft({
    required String threadId,
    required String parentMessageId,
  });

  Future<void> deleteMessage(String messageId);

  Future<void> deleteThread(String threadId);

  Future<void> restoreMessage(String messageId);

  Future<void> restoreDeletedThread(String threadId);

  Future<void> purgeDeletedBefore(DateTime cutoff);

  Future<List<MessageSearchResult>> search(String query);

  Future<void> close();
}
