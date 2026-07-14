import 'dart:async';

import 'package:flutter/widgets.dart';

import 'app.dart';
import 'application/mail_sync_coordinator.dart';
import 'data/local/app_database.dart';
import 'data/local/drift_letter_repository.dart';
import 'data/remote/gmail_mail_gateway.dart';
import 'data/remote/google_gmail_session.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase.defaults();
  final repository = DriftLetterRepository(database);
  final gmailSession = GoogleGmailSession();
  final syncCoordinator = MailSyncCoordinator(
    repository,
    GmailMailGateway(gmailSession),
  );
  runApp(
    ToMyselfApp(
      repository: repository,
      gmailSession: gmailSession,
      syncCoordinator: syncCoordinator,
    ),
  );
  unawaited(
    gmailSession.initialize().then((_) => syncCoordinator.pushPending()),
  );
}
