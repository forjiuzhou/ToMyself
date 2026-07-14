import 'models.dart';

abstract interface class LetterRepository {
  Stream<List<ThreadSummary>> watchThreads();

  Stream<LetterThread?> watchThread(String threadId);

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

  Future<List<MessageSearchResult>> search(String query);

  Future<void> close();
}
