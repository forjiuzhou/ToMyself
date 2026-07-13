import '../../domain/models.dart';

class RemoteMailReceipt {
  const RemoteMailReceipt({required this.messageId, required this.threadId});

  final String messageId;
  final String threadId;
}

abstract interface class MailGateway {
  Future<RemoteMailReceipt> send(LetterMessage message);

  Stream<List<LetterMessage>> changesAfter(String? cursor);
}
