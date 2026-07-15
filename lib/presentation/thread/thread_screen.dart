import 'dart:async';

import 'package:flutter/material.dart';

import '../../application/file_archive_coordinator.dart';
import '../../application/mail_sync_coordinator.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/letter_repository.dart';
import '../../domain/models.dart';
import '../../domain/thread_path.dart';
import '../formatters.dart';
import '../widgets/constrained_page.dart';
import '../widgets/message_sync_status.dart';
import 'context_writing_screen.dart';

class ThreadScreen extends StatelessWidget {
  const ThreadScreen({
    super.key,
    required this.repository,
    required this.threadId,
    this.syncCoordinator,
    this.fileArchiveCoordinator,
  });

  final LetterRepository repository;
  final String threadId;
  final MailSyncCoordinator? syncCoordinator;
  final FileArchiveCoordinator? fileArchiveCoordinator;

  Future<void> _openWriting(BuildContext context, LetterMessage message) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ContextWritingScreen(
          repository: repository,
          threadId: threadId,
          parentMessageId: message.id,
          syncCoordinator: syncCoordinator,
          fileArchiveCoordinator: fileArchiveCoordinator,
        ),
      ),
    );
  }

  Future<void> _deleteMessage(
    BuildContext context,
    LetterMessage message,
    int remainingCount,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    await repository.deleteMessage(message.id);
    _syncDeletion();
    if (remainingCount == 0 && navigator.canPop()) {
      navigator.pop();
    }
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: const Text('已移到最近删除'),
        action: SnackBarAction(
          label: '撤销',
          onPressed: () async {
            await repository.restoreMessage(message.id);
            _syncDeletion();
          },
        ),
      ),
    );
  }

  Future<void> _deleteThread(BuildContext context, int messageCount) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('删除整组信件？'),
        content: Text('$messageCount 封信会移到最近删除。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    await repository.deleteThread(threadId);
    _syncDeletion();
    navigator.pop();
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: const Text('已移到最近删除'),
        action: SnackBarAction(
          label: '撤销',
          onPressed: () async {
            await repository.restoreDeletedThread(threadId);
            _syncDeletion();
          },
        ),
      ),
    );
  }

  void _syncDeletion() {
    final archive = fileArchiveCoordinator;
    if (archive != null) unawaited(archive.syncAll());
    final sync = syncCoordinator;
    if (sync != null) unawaited(sync.pushPending());
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<LetterThread?>(
      stream: repository.watchThread(threadId),
      builder: (context, snapshot) {
        final thread = snapshot.data;
        final messages =
            thread?.messages
                .where((message) => !message.isDeleted)
                .toList(growable: false) ??
            const <LetterMessage>[];
        return Scaffold(
          appBar: AppBar(
            title: Text(
              thread?.subject ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              if (messages.isNotEmpty)
                PopupMenuButton<String>(
                  tooltip: '更多',
                  icon: const Icon(Icons.more_horiz),
                  onSelected: (value) {
                    if (value == 'delete') {
                      unawaited(_deleteThread(context, messages.length));
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline, color: AppColors.warm),
                          SizedBox(width: 10),
                          Text('删除整组信件'),
                        ],
                      ),
                    ),
                  ],
                ),
              const SizedBox(width: 4),
            ],
          ),
          body: thread == null
              ? snapshot.hasError
                    ? const Center(child: Text('这组信件暂时无法读取'))
                    : const Center(child: CircularProgressIndicator())
              : messages.isEmpty
              ? const SizedBox.shrink()
              : Column(
                  children: [
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
                        itemCount: messages.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 18),
                        itemBuilder: (context, index) {
                          final message = messages[index];
                          return Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 720),
                              child: Dismissible(
                                key: ValueKey(message.id),
                                direction: DismissDirection.endToStart,
                                background: const _DeleteBackground(),
                                onDismissed: (_) => unawaited(
                                  _deleteMessage(
                                    context,
                                    message,
                                    messages.length - 1,
                                  ),
                                ),
                                child: _MessageBlock(
                                  message: message,
                                  parent: parentOf(thread, message),
                                  onOpenContext: () =>
                                      _openWriting(context, message),
                                  onContinue: () =>
                                      _openWriting(context, message),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    _ContinueBar(
                      onTap: () => _openWriting(context, messages.last),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _MessageBlock extends StatelessWidget {
  const _MessageBlock({
    required this.message,
    required this.parent,
    required this.onOpenContext,
    required this.onContinue,
  });

  final LetterMessage message;
  final LetterMessage? parent;
  final VoidCallback onOpenContext;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(left: BorderSide(color: AppColors.primary, width: 3)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 10, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    formatMessageDate(message.createdAt),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.mutedInk,
                    ),
                  ),
                ),
                MessageSyncStatus(message: message),
                const SizedBox(width: 2),
                IconButton(
                  onPressed: onContinue,
                  tooltip: '从这里续写',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.edit_outlined, size: 20),
                ),
              ],
            ),
            if (parent != null) ...[
              const SizedBox(height: 4),
              InkWell(
                onTap: onOpenContext,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.reply,
                        size: 17,
                        color: AppColors.mutedInk,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          parent!.isDeleted
                              ? '回复对象已删除'
                              : _preview(parent!.body),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(color: AppColors.mutedInk),
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        size: 19,
                        color: AppColors.mutedInk,
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 9),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: SelectableText(
                message.body,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _preview(String body) {
    final value = body.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (value.runes.length <= 36) return value;
    return '${String.fromCharCodes(value.runes.take(36))}…';
  }
}

class _ContinueBar extends StatelessWidget {
  const _ContinueBar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      child: SafeArea(
        top: false,
        child: Container(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.line)),
          ),
          child: ConstrainedPage(
            child: InkWell(
              onTap: onTap,
              child: SizedBox(
                height: 58,
                child: Row(
                  children: [
                    const Icon(
                      Icons.edit_outlined,
                      size: 20,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Text(
                        '写下回应…',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.mutedInk,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.warm,
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 20),
      child: const Icon(Icons.delete_outline, color: Colors.white),
    );
  }
}
