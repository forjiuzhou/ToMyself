import 'models.dart';

abstract interface class LetterRepository {
  Stream<List<ThreadSummary>> watchThreads();

  Stream<LetterThread?> watchThread(String threadId);

  Future<String> write({required String subject, required String body});

  Future<void> reply({
    required String threadId,
    required String parentMessageId,
    required String body,
  });

  Future<List<MessageSearchResult>> search(String query);

  Future<void> close();
}
