import 'dart:async';

import '../data/remote/mail_gateway.dart';
import '../domain/mail_sync.dart';

enum MailSyncOutcome { completed, alreadyRunning, disconnected }

class MailSyncResult {
  const MailSyncResult({required this.outcome, required this.syncedCount});

  final MailSyncOutcome outcome;
  final int syncedCount;
}

final class MailSyncCoordinator {
  MailSyncCoordinator(this._store, this._gateway, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final MailSyncStore _store;
  final MailGateway _gateway;
  final DateTime Function() _now;
  Future<MailSyncResult>? _activeRun;

  Future<MailSyncResult> pushPending() {
    final active = _activeRun;
    if (active != null) {
      return active.then(
        (result) => MailSyncResult(
          outcome: MailSyncOutcome.alreadyRunning,
          syncedCount: result.syncedCount,
        ),
      );
    }

    final run = _pushPending();
    _activeRun = run;
    return run.whenComplete(() => _activeRun = null);
  }

  Future<MailSyncResult> _pushPending() async {
    if (!await _gateway.isConnected()) {
      return const MailSyncResult(
        outcome: MailSyncOutcome.disconnected,
        syncedCount: 0,
      );
    }

    await _store.recoverInterruptedSends();
    await _store.enqueueLocalMessages();

    var syncedCount = 0;
    for (var processed = 0; processed < 100; processed++) {
      final outgoing = await _store.nextPendingMessage(dueBefore: _now());
      if (outgoing == null) break;

      final attempt = await _store.markSending(
        outgoing.localMessageId,
        at: _now(),
      );

      try {
        RemoteMailIdentity? remote;
        if (attempt > 1) {
          remote = await _gateway.findByRfcMessageId(outgoing.rfcMessageId);
        }
        remote ??= await _gateway.send(outgoing);
        await _store.markSynced(outgoing.localMessageId, remote, at: _now());
        syncedCount++;
      } on MailGatewayException catch (error) {
        final shouldContinue = await _handleGatewayError(
          outgoing.localMessageId,
          attempt,
          error,
        );
        if (!shouldContinue) break;
      } catch (error) {
        await _store.markForRetry(
          outgoing.localMessageId,
          nextAttemptAt: _now().add(_retryDelay(attempt)),
          error: '发送结果未知，将在稍后核对',
        );
        break;
      }
    }

    return MailSyncResult(
      outcome: MailSyncOutcome.completed,
      syncedCount: syncedCount,
    );
  }

  Future<bool> _handleGatewayError(
    String localMessageId,
    int attempt,
    MailGatewayException error,
  ) async {
    switch (error.kind) {
      case MailFailureKind.permanent:
        await _store.markFailed(localMessageId, error: error.message);
        return true;
      case MailFailureKind.authorization:
        await _store.markForRetry(
          localMessageId,
          nextAttemptAt: null,
          error: '需要重新连接 Gmail',
        );
        return false;
      case MailFailureKind.transient:
        await _store.markForRetry(
          localMessageId,
          nextAttemptAt: _now().add(_retryDelay(attempt)),
          error: '网络暂时不可用，将自动重试',
        );
        return false;
      case MailFailureKind.ambiguous:
        await _store.markForRetry(
          localMessageId,
          nextAttemptAt: _now().add(_retryDelay(attempt)),
          error: '发送结果未知，将在稍后核对',
        );
        return false;
    }
  }

  static Duration _retryDelay(int attempt) {
    const delays = <Duration>[
      Duration(seconds: 5),
      Duration(seconds: 30),
      Duration(minutes: 2),
      Duration(minutes: 10),
      Duration(hours: 1),
    ];
    final index = (attempt - 1).clamp(0, delays.length - 1);
    return delays[index];
  }
}
