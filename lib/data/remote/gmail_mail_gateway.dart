import 'dart:async';
import 'dart:convert';

import 'package:googleapis/gmail/v1.dart' as gmail;
import 'package:http/http.dart' as http;

import '../../domain/mail_sync.dart';
import 'google_gmail_session.dart';
import 'mail_gateway.dart';
import 'to_myself_mime_codec.dart';

final class GmailMailGateway implements MailGateway {
  GmailMailGateway(
    this._session, [
    this._mimeCodec = const ToMyselfMimeCodec(),
  ]);

  static const labelName = 'ToMyself';

  final GoogleGmailSession _session;
  final ToMyselfMimeCodec _mimeCodec;
  String? _cachedLabelId;
  String? _cachedLabelAccount;

  @override
  Future<bool> isConnected() async => _session.value.isConnected;

  @override
  Future<RemoteMailIdentity?> findByRfcMessageId(String rfcMessageId) async {
    try {
      return await _withApi((api) async {
        final response = await api.users.messages.list(
          'me',
          q: 'rfc822msgid:$rfcMessageId',
          maxResults: 1,
          includeSpamTrash: true,
        );
        final message = response.messages?.firstOrNull;
        final messageId = message?.id;
        final threadId = message?.threadId;
        if (messageId == null || threadId == null) return null;
        final labelId = await _ensureLabel(api);
        await _applyLabel(api, messageId, labelId);
        return RemoteMailIdentity(messageId: messageId, threadId: threadId);
      });
    } on MailGatewayException {
      rethrow;
    } catch (error) {
      throw _classify(error, ambiguous: false);
    }
  }

  @override
  Future<RemoteMailIdentity> send(OutgoingMail message) async {
    try {
      return await _withApi((api) async {
        final email = _session.value.email;
        if (email == null) {
          throw const MailGatewayException(
            '需要连接 Gmail',
            kind: MailFailureKind.authorization,
          );
        }
        final labelId = await _ensureLabel(api);
        final raw = _mimeCodec.encode(
          message,
          accountEmail: email,
          displayName: _session.value.displayName,
        );
        final request = gmail.Message(
          threadId: message.remoteThreadId,
          labelIds: [labelId],
        )..rawAsBytes = utf8.encode(raw);

        final sent = await api.users.messages.send(
          request,
          'me',
          $fields: 'id,threadId,historyId,labelIds',
        );
        final messageId = sent.id;
        final threadId = sent.threadId;
        if (messageId == null || threadId == null) {
          throw const MailGatewayException(
            'Gmail 未返回邮件标识，将在稍后核对',
            kind: MailFailureKind.ambiguous,
          );
        }
        if (!(sent.labelIds ?? const <String>[]).contains(labelId)) {
          try {
            await _applyLabel(api, messageId, labelId);
          } catch (error) {
            throw MailGatewayException(
              '邮件已发送，正在确认 Gmail 标签',
              kind: MailFailureKind.ambiguous,
            );
          }
        }
        return RemoteMailIdentity(
          messageId: messageId,
          threadId: threadId,
          historyId: sent.historyId,
        );
      });
    } on MailGatewayException {
      rethrow;
    } catch (error) {
      throw _classify(error, ambiguous: true);
    }
  }

  @override
  Future<void> trash(String remoteMessageId) async {
    try {
      await _withApi((api) => api.users.messages.trash('me', remoteMessageId));
    } on MailGatewayException {
      rethrow;
    } catch (error) {
      throw _classify(error, ambiguous: true);
    }
  }

  @override
  Future<void> restore(String remoteMessageId) async {
    try {
      await _withApi(
        (api) => api.users.messages.untrash('me', remoteMessageId),
      );
    } on MailGatewayException {
      rethrow;
    } catch (error) {
      throw _classify(error, ambiguous: true);
    }
  }

  Future<T> _withApi<T>(
    Future<T> Function(gmail.GmailApi api) operation,
  ) async {
    final client = await _session.createClient();
    try {
      return await operation(gmail.GmailApi(client));
    } finally {
      client.close();
    }
  }

  Future<String> _ensureLabel(gmail.GmailApi api) async {
    final account = _session.value.email;
    if (_cachedLabelAccount == account && _cachedLabelId != null) {
      return _cachedLabelId!;
    }

    final labels = await api.users.labels.list('me');
    for (final label in labels.labels ?? const <gmail.Label>[]) {
      final id = label.id;
      if (label.name == labelName && id != null) {
        _cachedLabelAccount = account;
        _cachedLabelId = id;
        return id;
      }
    }

    final created = await api.users.labels.create(
      gmail.Label(
        name: labelName,
        labelListVisibility: 'labelShow',
        messageListVisibility: 'show',
      ),
      'me',
    );
    final id = created.id;
    if (id == null) {
      throw const MailGatewayException(
        '无法创建 ToMyself Gmail 标签',
        kind: MailFailureKind.permanent,
      );
    }
    _cachedLabelAccount = account;
    _cachedLabelId = id;
    return id;
  }

  Future<void> _applyLabel(
    gmail.GmailApi api,
    String messageId,
    String labelId,
  ) async {
    await api.users.messages.modify(
      gmail.ModifyMessageRequest(addLabelIds: [labelId]),
      'me',
      messageId,
      $fields: 'id,threadId,labelIds',
    );
  }

  static MailGatewayException _classify(
    Object error, {
    required bool ambiguous,
  }) {
    if (error is MailGatewayException) return error;
    if (error is gmail.DetailedApiRequestError) {
      final status = error.status;
      final reasons = error.errors.map((detail) => detail.reason).toSet();
      final isRateLimited = reasons.any(
        const {
          'rateLimitExceeded',
          'userRateLimitExceeded',
          'quotaExceeded',
          'backendError',
        }.contains,
      );
      if (status == 401 || (status == 403 && !isRateLimited)) {
        return const MailGatewayException(
          '需要重新授权 Gmail',
          kind: MailFailureKind.authorization,
        );
      }
      if (isRateLimited ||
          status == 408 ||
          status == 429 ||
          (status != null && status >= 500)) {
        return const MailGatewayException(
          'Gmail 暂时不可用',
          kind: MailFailureKind.transient,
        );
      }
      return const MailGatewayException(
        'Gmail 拒绝了这封信',
        kind: MailFailureKind.permanent,
      );
    }
    if (error is TimeoutException || error is http.ClientException) {
      return MailGatewayException(
        ambiguous ? '发送结果未知' : '网络暂时不可用',
        kind: ambiguous ? MailFailureKind.ambiguous : MailFailureKind.transient,
      );
    }
    return MailGatewayException(
      ambiguous ? '发送结果未知' : 'Gmail 暂时不可用',
      kind: ambiguous ? MailFailureKind.ambiguous : MailFailureKind.transient,
    );
  }
}
