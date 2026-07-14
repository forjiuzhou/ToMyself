import 'package:flutter_test/flutter_test.dart';
import 'package:tomyself/domain/models.dart';
import 'package:tomyself/domain/thread_path.dart';

void main() {
  test('a branched reply only includes its own ancestors', () {
    final root = _message('a');
    final second = _message('b', parentId: root.id);
    final third = _message('c', parentId: second.id);
    final branch = _message('d', parentId: root.id);
    final thread = LetterThread(
      id: 'thread',
      subject: '方向',
      createdAt: root.createdAt,
      updatedAt: branch.createdAt,
      messages: [root, second, third, branch],
    );

    expect(pathToMessage(thread, third.id).map((message) => message.id), [
      'a',
      'b',
      'c',
    ]);
    expect(pathToMessage(thread, branch.id).map((message) => message.id), [
      'a',
      'd',
    ]);
  });

  test('a broken or cyclic parent chain stays finite', () {
    final first = _message('a', parentId: 'b');
    final second = _message('b', parentId: 'a');
    final thread = LetterThread(
      id: 'thread',
      subject: '方向',
      createdAt: first.createdAt,
      updatedAt: second.createdAt,
      messages: [first, second],
    );

    expect(pathToMessage(thread, first.id), hasLength(2));
    expect(pathToMessage(thread, 'missing'), isEmpty);
  });
}

LetterMessage _message(String id, {String? parentId}) {
  return LetterMessage(
    id: id,
    threadId: 'thread',
    parentMessageId: parentId,
    subject: '方向',
    body: id,
    createdAt: DateTime(2026, 7, 15, 9, id.codeUnitAt(0)),
    syncState: MessageSyncState.localOnly,
    rfcMessageId: '<$id@app.tomyself>',
    syncAttempts: 0,
  );
}
