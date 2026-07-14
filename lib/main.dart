import 'dart:async';

import 'package:flutter/widgets.dart';

import 'app.dart';
import 'application/file_archive_coordinator.dart';
import 'application/mail_sync_coordinator.dart';
import 'data/local/app_database.dart';
import 'data/local/drift_letter_repository.dart';
import 'data/remote/gmail_mail_gateway.dart';
import 'data/remote/google_gmail_session.dart';
import 'data/remote/platform_file_archive_gateway.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase.defaults();
  final repository = DriftLetterRepository(database);
  final gmailSession = GoogleGmailSession();
  final syncCoordinator = MailSyncCoordinator(
    repository,
    GmailMailGateway(gmailSession),
  );
  final fileArchiveCoordinator = FileArchiveCoordinator(
    repository,
    const PlatformFileArchiveGateway(),
  );
  runApp(
    ToMyselfApp(
      repository: repository,
      gmailSession: gmailSession,
      syncCoordinator: syncCoordinator,
      fileArchiveCoordinator: fileArchiveCoordinator,
    ),
  );
  unawaited(
    gmailSession.initialize().then((_) => syncCoordinator.pushPending()),
  );
}
