import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tomyself/application/mail_sync_coordinator.dart';
import 'package:tomyself/data/local/app_database.dart';
import 'package:tomyself/data/local/drift_letter_repository.dart';
import 'package:tomyself/data/remote/mail_gateway.dart';
import 'package:tomyself/domain/mail_sync.dart';
import 'package:tomyself/domain/models.dart';

void main() {
  late AppDatabase database;
  late DriftLetterRepository repository;
  late _FakeMailGateway gateway;
  late DateTime now;
  late MailSyncCoordinator coordinator;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = DriftLetterRepository(database);
    gateway = _FakeMailGateway();
    now = DateTime(2026, 7, 15, 10);
    coordinator = MailSyncCoordinator(repository, gateway, now: () => now);
  });

  tearDown(() => repository.close());

  test('a disconnected run keeps local messages local only', () async {
    gateway.connected = false;
    final threadId = await repository.write(subject: '离线', body: '先写下来。');

    final result = await coordinator.pushPending();
    final thread = await repository.watchThread(threadId).first;

    expect(result.outcome, MailSyncOutcome.disconnected);
    expect(gateway.sent, isEmpty);
    expect(thread!.messages.single.syncState, MessageSyncState.localOnly);
  });

  test(
    'sends the root before a reply and preserves the reference chain',
    () async {
      final threadId = await repository.write(subject: '职业', body: '先记录现在的判断。');
      final root =
          (await repository.watchThread(threadId).first)!.messages.single;
      await repository.reply(
        threadId: threadId,
        parentMessageId: root.id,
        body: '过一段时间再回应。',
      );

      final result = await coordinator.pushPending();
      final thread = await repository.watchThread(threadId).first;

      expect(result.syncedCount, 2);
      expect(gateway.sent, hasLength(2));
      expect(gateway.sent.first.localMessageId, root.id);
      expect(gateway.sent.last.inReplyTo, root.rfcMessageId);
      expect(gateway.sent.last.references, [root.rfcMessageId]);
      expect(gateway.sent.last.remoteThreadId, 'gmail-thread-1');
      expect(thread!.remoteThreadId, 'gmail-thread-1');
      expect(
        thread.messages.map((message) => message.syncState),
        everyElement(MessageSyncState.synced),
      );
    },
  );

  test('reconciles an ambiguous send instead of sending a duplicate', () async {
    gateway.loseFirstSendReceipt = true;
    final threadId = await repository.write(subject: '幂等', body: '发送结果未知时先查询。');

    await coordinator.pushPending();
    var message =
        (await repository.watchThread(threadId).first)!.messages.single;
    expect(message.syncState, MessageSyncState.pending);
    expect(message.syncAttempts, 1);
    expect(gateway.sent, hasLength(1));

    now = now.add(const Duration(seconds: 6));
    await coordinator.pushPending();
    message = (await repository.watchThread(threadId).first)!.messages.single;

    expect(message.syncState, MessageSyncState.synced);
    expect(message.syncAttempts, 2);
    expect(gateway.sent, hasLength(1));
    expect(gateway.lookups, [message.rfcMessageId]);
  });

  test('moves a synced message to Gmail trash and restores it', () async {
    final threadId = await repository.write(subject: '删除', body: '稍后删掉。');
    await coordinator.pushPending();
    var message =
        (await repository.watchThread(threadId).first)!.messages.single;

    await repository.deleteMessage(message.id);
    final deleted = await coordinator.pushPending();
    message = (await repository.watchThread(threadId).first)!.messages.single;

    expect(deleted.mutatedCount, 1);
    expect(gateway.trashed, [message.remoteMessageId]);
    expect(message.mailMutationState, MailMutationState.trashed);

    await repository.restoreMessage(message.id);
    final restored = await coordinator.pushPending();
    message = (await repository.watchThread(threadId).first)!.messages.single;

    expect(restored.mutatedCount, 1);
    expect(gateway.restored, [message.remoteMessageId]);
    expect(message.mailMutationState, MailMutationState.none);
  });
}

final class _FakeMailGateway implements MailGateway {
  bool connected = true;
  bool loseFirstSendReceipt = false;
  final sent = <OutgoingMail>[];
  final lookups = <String>[];
  final trashed = <String>[];
  final restored = <String>[];
  final _remoteByRfcMessageId = <String, RemoteMailIdentity>{};

  @override
  Future<bool> isConnected() async => connected;

  @override
  Future<RemoteMailIdentity?> findByRfcMessageId(String rfcMessageId) async {
    lookups.add(rfcMessageId);
    return _remoteByRfcMessageId[rfcMessageId];
  }

  @override
  Future<RemoteMailIdentity> send(OutgoingMail message) async {
    sent.add(message);
    final remote = RemoteMailIdentity(
      messageId: 'gmail-message-${sent.length}',
      threadId: message.remoteThreadId ?? 'gmail-thread-${sent.length}',
      historyId: '${1000 + sent.length}',
    );
    _remoteByRfcMessageId[message.rfcMessageId] = remote;
    if (loseFirstSendReceipt && sent.length == 1) {
      throw const MailGatewayException(
        'The request completed but its response was lost.',
        kind: MailFailureKind.ambiguous,
      );
    }
    return remote;
  }

  @override
  Future<void> trash(String remoteMessageId) async {
    trashed.add(remoteMessageId);
  }

  @override
  Future<void> restore(String remoteMessageId) async {
    restored.add(remoteMessageId);
  }
}
