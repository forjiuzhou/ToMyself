import 'package:flutter/material.dart';

import 'application/file_archive_coordinator.dart';
import 'application/mail_sync_coordinator.dart';
import 'core/theme/app_theme.dart';
import 'data/remote/google_gmail_session.dart';
import 'domain/letter_repository.dart';
import 'presentation/home/home_screen.dart';

class ToMyselfApp extends StatelessWidget {
  const ToMyselfApp({
    super.key,
    required this.repository,
    this.gmailSession,
    this.syncCoordinator,
    this.fileArchiveCoordinator,
  });

  final LetterRepository repository;
  final GoogleGmailSession? gmailSession;
  final MailSyncCoordinator? syncCoordinator;
  final FileArchiveCoordinator? fileArchiveCoordinator;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ToMyself',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: HomeScreen(
        repository: repository,
        gmailSession: gmailSession,
        syncCoordinator: syncCoordinator,
        fileArchiveCoordinator: fileArchiveCoordinator,
      ),
    );
  }
}
