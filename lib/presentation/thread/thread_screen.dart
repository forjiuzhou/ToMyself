import 'dart:async';

import 'package:flutter/material.dart';

import '../../application/mail_sync_coordinator.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/letter_repository.dart';
import '../../domain/models.dart';
import '../formatters.dart';
import '../widgets/constrained_page.dart';

class ThreadScreen extends StatefulWidget {
  const ThreadScreen({
    super.key,
    required this.repository,
    required this.threadId,
    this.syncCoordinator,
  });

  final LetterRepository repository;
  final String threadId;
  final MailSyncCoordinator? syncCoordinator;

  @override
  State<ThreadScreen> createState() => _ThreadScreenState();
}

class _ThreadScreenState extends State<ThreadScreen> {
  final _replyController = TextEditingController();
  final _replyFocus = FocusNode();
  LetterMessage? _replyingTo;
  bool _sending = false;

  @override
  void dispose() {
    _replyController.dispose();
    _replyFocus.dispose();
    super.dispose();
  }

  void _chooseParent(LetterMessage message) {
    setState(() => _replyingTo = message);
    _replyFocus.requestFocus();
  }

  Future<void> _reply(LetterThread thread) async {
    final body = _replyController.text.trim();
    if (body.isEmpty || _sending) return;
    final parent = _replyingTo ?? thread.messages.last;
    setState(() => _sending = true);
    try {
      await widget.repository.reply(
        threadId: thread.id,
        parentMessageId: parent.id,
        body: body,
      );
      final syncCoordinator = widget.syncCoordinator;
      if (syncCoordinator != null) {
        unawaited(syncCoordinator.pushPending());
      }
      _replyController.clear();
      _replyFocus.unfocus();
      setState(() => _replyingTo = null);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<LetterThread?>(
      stream: widget.repository.watchThread(widget.threadId),
      builder: (context, snapshot) {
        final thread = snapshot.data;
        return Scaffold(
          appBar: AppBar(
            title: Text(
              thread?.subject ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          body: thread == null
              ? snapshot.hasError
                    ? const Center(child: Text('这组信件暂时无法读取'))
                    : const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
                        itemCount: thread.messages.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 18),
                        itemBuilder: (context, index) {
                          final message = thread.messages[index];
                          return Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 720),
                              child: _MessageBlock(
                                message: message,
                                parent: _parentFor(thread, message),
                                onReply: () => _chooseParent(message),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    _ReplyComposer(
                      controller: _replyController,
                      focusNode: _replyFocus,
                      replyingTo: _replyingTo,
                      sending: _sending,
                      onCancelReplyTarget: () =>
                          setState(() => _replyingTo = null),
                      onSend: () => _reply(thread),
                    ),
                  ],
                ),
        );
      },
    );
  }

  LetterMessage? _parentFor(LetterThread thread, LetterMessage message) {
    final parentId = message.parentMessageId;
    if (parentId == null) return null;
    for (final candidate in thread.messages) {
      if (candidate.id == parentId) return candidate;
    }
    return null;
  }
}

class _MessageBlock extends StatelessWidget {
  const _MessageBlock({
    required this.message,
    required this.parent,
    required this.onReply,
  });

  final LetterMessage message;
  final LetterMessage? parent;
  final VoidCallback onReply;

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
                _MessageSyncStatus(message: message),
                const SizedBox(width: 2),
                IconButton(
                  onPressed: onReply,
                  tooltip: '回复这封信',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.reply, size: 20),
                ),
              ],
            ),
            if (parent != null) ...[
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.paper,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  parent!.body.replaceAll('\n', ' '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: AppColors.mutedInk),
                ),
              ),
            ],
            const SizedBox(height: 13),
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
}

class _MessageSyncStatus extends StatelessWidget {
  const _MessageSyncStatus({required this.message});

  final LetterMessage message;

  @override
  Widget build(BuildContext context) {
    final (icon, label, color) = switch (message.syncState) {
      MessageSyncState.localOnly => (
        Icons.cloud_off_outlined,
        '仅在此设备',
        AppColors.mutedInk,
      ),
      MessageSyncState.pending => (
        Icons.schedule,
        '等待 Gmail',
        AppColors.mutedInk,
      ),
      MessageSyncState.sending => (
        Icons.cloud_upload_outlined,
        '正在存入',
        AppColors.primary,
      ),
      MessageSyncState.synced => (
        Icons.cloud_done_outlined,
        '已存入 Gmail',
        AppColors.primary,
      ),
      MessageSyncState.failed => (Icons.error_outline, '存入失败', AppColors.warm),
    };

    return Tooltip(
      message: message.lastSyncError ?? label,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

class _ReplyComposer extends StatelessWidget {
  const _ReplyComposer({
    required this.controller,
    required this.focusNode,
    required this.replyingTo,
    required this.sending,
    required this.onCancelReplyTarget,
    required this.onSend,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final LetterMessage? replyingTo;
  final bool sending;
  final VoidCallback onCancelReplyTarget;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      elevation: 8,
      shadowColor: Colors.black12,
      child: SafeArea(
        top: false,
        child: ConstrainedPage(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (replyingTo != null)
                  Row(
                    children: [
                      const Icon(
                        Icons.subdirectory_arrow_right,
                        size: 17,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          '回复 ${formatMessageDate(replyingTo!.createdAt)}',
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(color: AppColors.primary),
                        ),
                      ),
                      IconButton(
                        onPressed: onCancelReplyTarget,
                        tooltip: '取消指定回复',
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.close, size: 18),
                      ),
                    ],
                  ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: controller,
                        focusNode: focusNode,
                        minLines: 1,
                        maxLines: 5,
                        keyboardType: TextInputType.multiline,
                        decoration: const InputDecoration(
                          hintText: '回复自己',
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 9),
                    ListenableBuilder(
                      listenable: controller,
                      builder: (context, _) => IconButton.filled(
                        onPressed: controller.text.trim().isEmpty || sending
                            ? null
                            : onSend,
                        tooltip: '发送回复',
                        icon: sending
                            ? const SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.arrow_upward),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
