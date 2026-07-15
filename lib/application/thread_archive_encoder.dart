import 'dart:convert';

import '../domain/file_archive.dart';
import '../domain/models.dart';

class ThreadArchiveEncoder {
  const ThreadArchiveEncoder();

  List<FileArchiveDocument> encodeThread(LetterThread thread) {
    final threadFolder = '${_safeName(thread.subject)}--${_shortId(thread.id)}';
    return thread.messages
        .map(
          (message) => FileArchiveDocument(
            relativePath:
                '${message.isDeleted ? 'Recently Deleted' : 'Letters'}/'
                '$threadFolder/${_fileName(message)}.md',
            contents: _markdown(thread, message),
          ),
        )
        .toList(growable: false);
  }

  String _markdown(LetterThread thread, LetterMessage message) {
    final metadata = <String, Object?>{
      'format': 'tomyself.message',
      'version': 1,
      'threadId': thread.id,
      'threadSubject': thread.subject,
      'threadCreatedAt': thread.createdAt.toUtc().toIso8601String(),
      'messageId': message.id,
      'parentMessageId': message.parentMessageId,
      'subject': message.subject,
      'body': message.body,
      'createdAt': message.createdAt.toUtc().toIso8601String(),
      'rfcMessageId': message.rfcMessageId,
      'deletedAt': message.deletedAt?.toUtc().toIso8601String(),
    };
    final encodedMetadata = base64UrlEncode(utf8.encode(jsonEncode(metadata)));
    final heading = message.subject.replaceAll(RegExp(r'[\r\n]+'), ' ').trim();
    return '<!-- tomyself:v1:$encodedMetadata -->\n\n'
        '# $heading\n\n'
        '${message.body}\n';
  }

  String _fileName(LetterMessage message) {
    final value = message.createdAt.toUtc();
    return '${value.year.toString().padLeft(4, '0')}-'
        '${value.month.toString().padLeft(2, '0')}-'
        '${value.day.toString().padLeft(2, '0')}_'
        '${value.hour.toString().padLeft(2, '0')}-'
        '${value.minute.toString().padLeft(2, '0')}-'
        '${value.second.toString().padLeft(2, '0')}_'
        '${_shortId(message.id)}';
  }

  String _safeName(String value) {
    final normalized = value
        .replaceAll(RegExp(r'[/\\:\x00-\x1f]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final runes = normalized.isEmpty ? '未命名'.runes : normalized.runes;
    return String.fromCharCodes(runes.take(48));
  }

  String _shortId(String value) {
    final normalized = value.replaceAll('-', '');
    return normalized.length <= 10 ? normalized : normalized.substring(0, 10);
  }
}
