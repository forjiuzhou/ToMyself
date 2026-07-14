import 'dart:async';

import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/gmail/v1.dart' as gmail;
import 'package:googleapis_auth/googleapis_auth.dart' as google_auth;

import 'mail_gateway.dart';

enum GmailSessionStatus {
  initializing,
  signedOut,
  needsAuthorization,
  connecting,
  connected,
  configurationError,
  error,
}

class GmailSessionState {
  const GmailSessionState({
    required this.status,
    this.email,
    this.displayName,
    this.errorMessage,
  });

  const GmailSessionState.initializing()
    : this(status: GmailSessionStatus.initializing);

  final GmailSessionStatus status;
  final String? email;
  final String? displayName;
  final String? errorMessage;

  bool get isConnected => status == GmailSessionStatus.connected;
}

final class GoogleGmailSession extends ChangeNotifier
    implements ValueListenable<GmailSessionState> {
  GoogleGmailSession({GoogleSignIn? signIn})
    : _signIn = signIn ?? GoogleSignIn.instance;

  static const scopes = <String>[gmail.GmailApi.gmailModifyScope];

  final GoogleSignIn _signIn;
  GmailSessionState _value = const GmailSessionState.initializing();
  GoogleSignInAccount? _account;
  GoogleSignInClientAuthorization? _authorization;
  StreamSubscription<GoogleSignInAuthenticationEvent>? _authSubscription;
  Future<void>? _initialization;

  @override
  GmailSessionState get value => _value;

  Future<void> initialize() => _initialization ??= _initialize();

  Future<void> _initialize() async {
    try {
      await _signIn.initialize();
      _authSubscription = _signIn.authenticationEvents.listen(
        (event) => unawaited(_handleAuthenticationEvent(event)),
        onError: (Object error, StackTrace stackTrace) {
          _setError(error);
        },
      );
      final lightweight = _signIn.attemptLightweightAuthentication();
      final account = lightweight == null ? null : await lightweight;
      if (account == null) {
        if (_account == null) {
          _setValue(
            const GmailSessionState(status: GmailSessionStatus.signedOut),
          );
        }
      } else {
        await _setAccount(account);
      }
    } catch (error) {
      _setError(error);
    }
  }

  Future<void> connect() async {
    await initialize();
    _setValue(
      GmailSessionState(
        status: GmailSessionStatus.connecting,
        email: _account?.email,
        displayName: _account?.displayName,
      ),
    );
    try {
      final account = _account ?? await _signIn.authenticate(scopeHint: scopes);
      final authorization = await account.authorizationClient.authorizeScopes(
        scopes,
      );
      _account = account;
      _authorization = authorization;
      _setValue(
        GmailSessionState(
          status: GmailSessionStatus.connected,
          email: account.email,
          displayName: account.displayName,
        ),
      );
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        _setValue(
          GmailSessionState(
            status: _account == null
                ? GmailSessionStatus.signedOut
                : GmailSessionStatus.needsAuthorization,
            email: _account?.email,
            displayName: _account?.displayName,
          ),
        );
      } else {
        _setError(error);
      }
    } catch (error) {
      _setError(error);
    }
  }

  Future<void> signOut() async {
    await initialize();
    await _signIn.signOut();
    _account = null;
    _authorization = null;
    _setValue(const GmailSessionState(status: GmailSessionStatus.signedOut));
  }

  Future<google_auth.AuthClient> createClient() async {
    final account = _account;
    if (account == null) {
      throw const MailGatewayException(
        '需要连接 Gmail',
        kind: MailFailureKind.authorization,
      );
    }
    final authorization =
        await account.authorizationClient.authorizationForScopes(scopes) ??
        _authorization;
    if (authorization == null) {
      _setValue(
        GmailSessionState(
          status: GmailSessionStatus.needsAuthorization,
          email: account.email,
          displayName: account.displayName,
        ),
      );
      throw const MailGatewayException(
        '需要重新授权 Gmail',
        kind: MailFailureKind.authorization,
      );
    }
    _authorization = authorization;
    return authorization.authClient(scopes: scopes);
  }

  Future<void> _handleAuthenticationEvent(
    GoogleSignInAuthenticationEvent event,
  ) async {
    try {
      switch (event) {
        case GoogleSignInAuthenticationEventSignIn():
          await _setAccount(event.user);
        case GoogleSignInAuthenticationEventSignOut():
          _account = null;
          _authorization = null;
          _setValue(
            const GmailSessionState(status: GmailSessionStatus.signedOut),
          );
      }
    } catch (error) {
      _setError(error);
    }
  }

  Future<void> _setAccount(GoogleSignInAccount account) async {
    _account = account;
    final authorization = await account.authorizationClient
        .authorizationForScopes(scopes);
    _authorization = authorization;
    _setValue(
      GmailSessionState(
        status: authorization == null
            ? GmailSessionStatus.needsAuthorization
            : GmailSessionStatus.connected,
        email: account.email,
        displayName: account.displayName,
      ),
    );
  }

  void _setError(Object error) {
    final isConfigurationError =
        error is GoogleSignInException &&
        (error.code == GoogleSignInExceptionCode.clientConfigurationError ||
            error.code == GoogleSignInExceptionCode.providerConfigurationError);
    _setValue(
      GmailSessionState(
        status: isConfigurationError
            ? GmailSessionStatus.configurationError
            : GmailSessionStatus.error,
        email: _account?.email,
        displayName: _account?.displayName,
        errorMessage: isConfigurationError ? 'Google 登录尚未配置' : 'Gmail 暂时无法连接',
      ),
    );
  }

  void _setValue(GmailSessionState next) {
    _value = next;
    notifyListeners();
  }

  @override
  void dispose() {
    unawaited(_authSubscription?.cancel());
    super.dispose();
  }
}
