import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:tomyself/application/thread_archive_encoder.dart';
import 'package:tomyself/domain/models.dart';

void main() {
  test('archives readable markdown with recoverable message metadata', () {
    final root = _message(id: 'message-root', body: '最初的想法');
    final reply = _message(
      id: 'message-reply',
      parentId: root.id,
      body: '后来补充的判断',
    );
    final thread = LetterThread(
      id: 'thread-1234567890',
      subject: '工作/方向：下一步',
      createdAt: root.createdAt,
      updatedAt: reply.createdAt,
      messages: [root, reply],
    );

    final documents = const ThreadArchiveEncoder().encodeThread(thread);

    expect(documents, hasLength(2));
    expect(documents.first.relativePath, startsWith('Letters/工作 方向：下一步--'));
    expect(documents.first.relativePath, endsWith('messageroo.md'));
    expect(documents.last.contents, contains('# 工作/方向：下一步'));
    expect(documents.last.contents, endsWith('后来补充的判断\n'));

    final metadataLine = documents.last.contents.split('\n').first;
    final encoded = metadataLine
        .replaceFirst('<!-- tomyself:v1:', '')
        .replaceFirst(' -->', '');
    final metadata =
        jsonDecode(utf8.decode(base64Url.decode(encoded)))
            as Map<String, Object?>;
    expect(metadata['threadId'], thread.id);
    expect(metadata['messageId'], reply.id);
    expect(metadata['parentMessageId'], root.id);
    expect(metadata['body'], reply.body);
  });

  test('moves deleted messages into the recently deleted folder', () {
    final deletedAt = DateTime.utc(2026, 7, 16);
    final message = _message(
      id: 'message-deleted',
      body: '暂时删除',
      deletedAt: deletedAt,
    );
    final thread = LetterThread(
      id: 'thread-1234567890',
      subject: '删除测试',
      createdAt: message.createdAt,
      updatedAt: message.createdAt,
      messages: [message],
    );

    final document = const ThreadArchiveEncoder().encodeThread(thread).single;

    expect(document.relativePath, startsWith('Recently Deleted/'));
    final metadataLine = document.contents.split('\n').first;
    final encoded = metadataLine
        .replaceFirst('<!-- tomyself:v1:', '')
        .replaceFirst(' -->', '');
    final metadata =
        jsonDecode(utf8.decode(base64Url.decode(encoded)))
            as Map<String, Object?>;
    expect(metadata['deletedAt'], deletedAt.toIso8601String());
  });
}

LetterMessage _message({
  required String id,
  required String body,
  String? parentId,
  DateTime? deletedAt,
}) {
  return LetterMessage(
    id: id,
    threadId: 'thread-1234567890',
    parentMessageId: parentId,
    subject: '工作/方向：下一步',
    body: body,
    createdAt: DateTime.utc(2026, 7, 15, 5, parentId == null ? 1 : 2),
    syncState: MessageSyncState.localOnly,
    rfcMessageId: '<$id@app.tomyself>',
    syncAttempts: 0,
    deletedAt: deletedAt,
  );
}
