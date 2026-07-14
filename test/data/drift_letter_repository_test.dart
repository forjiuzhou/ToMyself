import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tomyself/data/local/app_database.dart';
import 'package:tomyself/data/local/drift_letter_repository.dart';

void main() {
  late AppDatabase database;
  late DriftLetterRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = DriftLetterRepository(database);
  });

  tearDown(() => repository.close());

  test('a new letter creates a thread and root message', () async {
    final threadId = await repository.write(
      subject: '为什么使用邮件模型',
      body: '因为回复天然保存了思考发生的上下文。',
    );

    final threads = await repository.watchThreads().first;
    final thread = await repository.watchThread(threadId).first;

    expect(threads, hasLength(1));
    expect(threads.single.subject, '为什么使用邮件模型');
    expect(threads.single.messageCount, 1);
    expect(thread, isNotNull);
    expect(thread!.messages.single.parentMessageId, isNull);
  });

  test('replying to an old message keeps the parent relationship', () async {
    final threadId = await repository.write(subject: '职业', body: '我现在想换一份工作。');
    final root =
        (await repository.watchThread(threadId).first)!.messages.single;

    await repository.reply(
      threadId: threadId,
      parentMessageId: root.id,
      body: '半年后再看，我真正想改变的是工作方式。',
    );

    final thread = await repository.watchThread(threadId).first;
    expect(thread!.messages, hasLength(2));
    expect(thread.messages.last.parentMessageId, root.id);
  });

  test('drafts stay attached to their reply targets', () async {
    final threadId = await repository.write(subject: '职业', body: '最初的想法');
    final root =
        (await repository.watchThread(threadId).first)!.messages.single;
    final replyId = await repository.reply(
      threadId: threadId,
      parentMessageId: root.id,
      body: '后来有了新的判断',
    );

    await repository.saveDraft(
      threadId: threadId,
      parentMessageId: root.id,
      body: '从最初的想法继续',
    );
    await repository.saveDraft(
      threadId: threadId,
      parentMessageId: replyId,
      body: '从新判断继续',
    );

    expect(
      await repository.loadDraft(threadId: threadId, parentMessageId: root.id),
      '从最初的想法继续',
    );
    expect(
      await repository.loadDraft(threadId: threadId, parentMessageId: replyId),
      '从新判断继续',
    );

    await repository.deleteDraft(threadId: threadId, parentMessageId: root.id);
    expect(
      await repository.loadDraft(threadId: threadId, parentMessageId: root.id),
      isNull,
    );
  });

  test('full text search finds message body and subject', () async {
    await repository.write(
      subject: 'Bitcoin 的长期判断',
      body: '波动不是风险本身，无法承受波动才是。',
    );
    await repository.write(subject: '周末', body: '去公园散步。');

    final byBody = await repository.search('波动');
    final bySubject = await repository.search('Bitcoin');
    final chineseSubstring = await repository.search('风险本身');

    expect(byBody, hasLength(1));
    expect(byBody.single.threadSubject, 'Bitcoin 的长期判断');
    expect(bySubject, hasLength(1));
    expect(chineseSubstring, hasLength(1));
  });
}
