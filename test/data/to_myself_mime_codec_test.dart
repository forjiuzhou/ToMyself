import 'package:enough_mail/mime.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tomyself/data/remote/to_myself_mime_codec.dart';
import 'package:tomyself/domain/mail_sync.dart';

void main() {
  const codec = ToMyselfMimeCodec();

  test('encodes a UTF-8 letter with stable ToMyself headers', () {
    final raw = codec.encode(
      OutgoingMail(
        localMessageId: 'message-1',
        localThreadId: 'thread-1',
        subject: '写给未来的自己',
        body: '今天的判断，不必急着成为结论。',
        createdAt: DateTime.utc(2026, 7, 15, 8, 30),
        rfcMessageId: '<message-1@app.tomyself>',
        references: const [],
        previousAttempts: 0,
      ),
      accountEmail: 'writer@gmail.com',
      displayName: 'Writer',
    );
    final message = MimeMessage.parseFromText(raw);

    expect(message.fromEmail, 'writer@gmail.com');
    expect(message.to?.single.email, 'writer@gmail.com');
    expect(message.decodeSubject(), '写给未来的自己');
    expect(message.decodeTextPlainPart(), '今天的判断，不必急着成为结论。');
    expect(message.decodeHeaderValue('Message-ID'), '<message-1@app.tomyself>');
    expect(message.decodeHeaderValue('X-ToMyself-Version'), '1');
    expect(message.decodeHeaderValue('X-ToMyself-Thread-ID'), 'thread-1');
    expect(message.decodeHeaderValue('X-ToMyself-Message-ID'), 'message-1');
  });

  test('encodes Gmail reply headers without changing the subject', () {
    final raw = codec.encode(
      OutgoingMail(
        localMessageId: 'message-3',
        localThreadId: 'thread-1',
        localParentMessageId: 'message-2',
        subject: '同一个主题',
        body: '回复过去的自己。',
        createdAt: DateTime.utc(2026, 7, 15, 9),
        rfcMessageId: '<message-3@app.tomyself>',
        inReplyTo: '<message-2@app.tomyself>',
        references: const [
          '<message-1@app.tomyself>',
          '<message-2@app.tomyself>',
        ],
        remoteThreadId: 'gmail-thread-1',
        previousAttempts: 0,
      ),
      accountEmail: 'writer@gmail.com',
    );
    final message = MimeMessage.parseFromText(raw);

    expect(message.decodeSubject(), '同一个主题');
    expect(
      message.decodeHeaderValue('In-Reply-To'),
      '<message-2@app.tomyself>',
    );
    expect(
      message.decodeHeaderValue('References'),
      '<message-1@app.tomyself> <message-2@app.tomyself>',
    );
    expect(message.decodeHeaderValue('X-ToMyself-Parent-ID'), 'message-2');
  });
}
