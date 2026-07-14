import 'dart:async';

import 'package:flutter/material.dart';

import '../../application/file_archive_coordinator.dart';
import '../../application/mail_sync_coordinator.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/letter_repository.dart';
import '../widgets/constrained_page.dart';

class ComposeScreen extends StatefulWidget {
  const ComposeScreen({
    super.key,
    required this.repository,
    this.syncCoordinator,
    this.fileArchiveCoordinator,
  });

  final LetterRepository repository;
  final MailSyncCoordinator? syncCoordinator;
  final FileArchiveCoordinator? fileArchiveCoordinator;

  @override
  State<ComposeScreen> createState() => _ComposeScreenState();
}

class _ComposeScreenState extends State<ComposeScreen> {
  final _subjectController = TextEditingController();
  final _bodyController = TextEditingController();
  final _bodyFocus = FocusNode();
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _bodyFocus.requestFocus(),
    );
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _bodyController.dispose();
    _bodyFocus.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_bodyController.text.trim().isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      final threadId = await widget.repository.write(
        subject: _subjectController.text,
        body: _bodyController.text,
      );
      final syncCoordinator = widget.syncCoordinator;
      if (syncCoordinator != null) {
        unawaited(syncCoordinator.pushPending());
      }
      final fileArchiveCoordinator = widget.fileArchiveCoordinator;
      if (fileArchiveCoordinator != null) {
        unawaited(fileArchiveCoordinator.syncThread(threadId));
      }
      if (mounted) Navigator.of(context).pop(threadId);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: _sending ? null : () => Navigator.of(context).pop(),
          tooltip: '关闭',
          icon: const Icon(Icons.close),
        ),
        title: const Text('新信'),
        actions: [
          ListenableBuilder(
            listenable: _bodyController,
            builder: (context, _) => IconButton.filled(
              onPressed: _bodyController.text.trim().isEmpty || _sending
                  ? null
                  : _send,
              tooltip: '发送',
              icon: _sending
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.arrow_upward),
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ConstrainedPage(
          child: Column(
            children: [
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    '给',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: AppColors.mutedInk),
                  ),
                  const SizedBox(width: 14),
                  const CircleAvatar(
                    radius: 15,
                    backgroundColor: Color(0xFFDCECE8),
                    foregroundColor: AppColors.primary,
                    child: Icon(Icons.person_outline, size: 17),
                  ),
                  const SizedBox(width: 9),
                  Text('自己', style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _subjectController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  hintText: '主题（可选）',
                  filled: false,
                  border: UnderlineInputBorder(),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: AppColors.line),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: AppColors.primary),
                  ),
                  contentPadding: EdgeInsets.symmetric(vertical: 13),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: TextField(
                  controller: _bodyController,
                  focusNode: _bodyFocus,
                  keyboardType: TextInputType.multiline,
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  style: Theme.of(context).textTheme.bodyLarge,
                  decoration: const InputDecoration(
                    hintText: '写下此刻想说的……',
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
