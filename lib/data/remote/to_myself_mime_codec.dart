import 'package:enough_mail/mime.dart';

import '../../domain/mail_sync.dart';

final class ToMyselfMimeCodec {
  const ToMyselfMimeCodec();

  static const protocolVersion = '1';

  String encode(
    OutgoingMail message, {
    required String accountEmail,
    String? displayName,
  }) {
    final address = MailAddress(displayName ?? 'ToMyself', accountEmail);
    final builder =
        MessageBuilder(
            text: message.body,
            transferEncoding: TransferEncoding.quotedPrintable,
            characterSet: CharacterSet.utf8,
          )
          ..from = [address]
          ..to = [address]
          ..subject = message.subject
          ..date = message.createdAt
          ..messageId = message.rfcMessageId
          ..setHeader('X-ToMyself-Version', protocolVersion)
          ..setHeader('X-ToMyself-Thread-ID', message.localThreadId)
          ..setHeader('X-ToMyself-Message-ID', message.localMessageId);

    final parentId = message.localParentMessageId;
    if (parentId != null) {
      builder.setHeader('X-ToMyself-Parent-ID', parentId);
    }
    final inReplyTo = message.inReplyTo;
    if (inReplyTo != null) {
      builder.setHeader('In-Reply-To', inReplyTo);
    }
    if (message.references.isNotEmpty) {
      builder.setHeader('References', message.references.join(' '));
    }

    return builder.buildMimeMessage().renderMessage();
  }
}
