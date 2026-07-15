import '../../domain/mail_sync.dart';

enum MailFailureKind { transient, ambiguous, authorization, permanent }

class MailGatewayException implements Exception {
  const MailGatewayException(this.message, {required this.kind});

  final String message;
  final MailFailureKind kind;

  @override
  String toString() => 'MailGatewayException($kind, $message)';
}

abstract interface class MailGateway {
  Future<bool> isConnected();

  Future<RemoteMailIdentity?> findByRfcMessageId(String rfcMessageId);

  Future<RemoteMailIdentity> send(OutgoingMail message);

  Future<void> trash(String remoteMessageId);

  Future<void> restore(String remoteMessageId);
}
