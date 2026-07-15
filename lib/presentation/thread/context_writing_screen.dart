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

class ContextWritingScreen extends StatefulWidget {
  const ContextWritingScreen({
    super.key,
    required this.repository,
    required this.threadId,
    required this.parentMessageId,
    this.syncCoordinator,
    this.fileArchiveCoordinator,
  });

  final LetterRepository repository;
  final String threadId;
  final String parentMessageId;
  final MailSyncCoordinator? syncCoordinator;
  final FileArchiveCoordinator? fileArchiveCoordinator;

  @override
  State<ContextWritingScreen> createState() => _ContextWritingScreenState();
}

class _ContextWritingScreenState extends State<ContextWritingScreen> {
  final _bodyController = TextEditingController();
  final _bodyFocus = FocusNode();
  final _scrollController = ScrollController();
  final _expandedMessages = <String>{};

  Timer? _draftTimer;
  late String _parentMessageId;
  bool _loadingDraft = true;
  bool _saving = false;
  bool _contextExpanded = true;
  bool _scrollAfterBuild = true;

  @override
  void initState() {
    super.initState();
    _parentMessageId = widget.parentMessageId;
    _bodyController.addListener(_onBodyChanged);
    _bodyFocus.addListener(_onFocusChanged);
    unawaited(_loadDraft(_parentMessageId));
  }

  @override
  void dispose() {
    _draftTimer?.cancel();
    if (!_saving && !_loadingDraft) {
      unawaited(_persistDraft(_parentMessageId, _bodyController.text));
    }
    _bodyController.dispose();
    _bodyFocus.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onBodyChanged() {
    if (_loadingDraft || _saving) return;
    _draftTimer?.cancel();
    final parentMessageId = _parentMessageId;
    final body = _bodyController.text;
    _draftTimer = Timer(
      const Duration(milliseconds: 500),
      () => unawaited(_persistDraft(parentMessageId, body)),
    );
    setState(() {});
  }

  void _onFocusChanged() {
    if (_bodyFocus.hasFocus && _contextExpanded && mounted) {
      setState(() => _contextExpanded = false);
    }
  }

  Future<void> _loadDraft(String parentMessageId) async {
    final body = await widget.repository.loadDraft(
      threadId: widget.threadId,
      parentMessageId: parentMessageId,
    );
    if (!mounted || parentMessageId != _parentMessageId) return;
    _loadingDraft = true;
    _bodyController.value = TextEditingValue(
      text: body ?? '',
      selection: TextSelection.collapsed(offset: body?.length ?? 0),
    );
    setState(() => _loadingDraft = false);
  }

  Future<void> _persistDraft(String parentMessageId, String body) {
    return widget.repository.saveDraft(
      threadId: widget.threadId,
      parentMessageId: parentMessageId,
      body: body,
    );
  }

  Future<void> _save() async {
    final body = _bodyController.text.trim();
    if (body.isEmpty || _saving || _loadingDraft) return;

    _draftTimer?.cancel();
    final previousParentId = _parentMessageId;
    setState(() => _saving = true);
    try {
      final messageId = await widget.repository.reply(
        threadId: widget.threadId,
        parentMessageId: previousParentId,
        body: body,
      );
      await widget.repository.deleteDraft(
        threadId: widget.threadId,
        parentMessageId: previousParentId,
      );
      if (!mounted) return;

      _loadingDraft = true;
      _bodyController.clear();
      setState(() {
        _parentMessageId = messageId;
        _loadingDraft = false;
        _saving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('已存下'), duration: Duration(seconds: 1)),
      );
      final syncCoordinator = widget.syncCoordinator;
      if (syncCoordinator != null) {
        unawaited(syncCoordinator.pushPending());
      }
      final fileArchiveCoordinator = widget.fileArchiveCoordinator;
      if (fileArchiveCoordinator != null) {
        unawaited(fileArchiveCoordinator.syncThread(widget.threadId));
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('暂时无法存下，请稍后再试')));
    }
  }

  Future<void> _switchParent(String messageId) async {
    if (messageId == _parentMessageId) return;
    _draftTimer?.cancel();
    if (!_loadingDraft) {
      await _persistDraft(_parentMessageId, _bodyController.text);
    }
    if (!mounted) return;

    _loadingDraft = true;
    _bodyController.clear();
    _bodyFocus.unfocus();
    setState(() {
      _parentMessageId = messageId;
      _contextExpanded = false;
    });
    await _loadDraft(messageId);
    if (!mounted) return;
    _bodyFocus.requestFocus();
  }

  void _toggleContext() {
    if (_contextExpanded) {
      setState(() => _contextExpanded = false);
      return;
    }
    _bodyFocus.unfocus();
    setState(() {
      _contextExpanded = true;
      _scrollAfterBuild = true;
    });
  }

  void _scheduleScrollToBottom() {
    if (!_scrollAfterBuild) return;
    _scrollAfterBuild = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<LetterThread?>(
      stream: widget.repository.watchThread(widget.threadId),
      builder: (context, snapshot) {
        final thread = snapshot.data;
        final path = thread == null
            ? const <LetterMessage>[]
            : pathToMessage(thread, _parentMessageId);
        if (_contextExpanded && path.isNotEmpty) {
          _scheduleScrollToBottom();
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(
              thread?.subject ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              IconButton(
                onPressed: path.isEmpty ? null : _toggleContext,
                tooltip: _contextExpanded ? '收起上下文' : '查看上下文',
                icon: Icon(
                  _contextExpanded
                      ? Icons.vertical_align_center
                      : Icons.view_agenda_outlined,
                ),
              ),
              ListenableBuilder(
                listenable: _bodyController,
                builder: (context, _) => TextButton(
                  onPressed:
                      _bodyController.text.trim().isEmpty ||
                          _saving ||
                          _loadingDraft
                      ? null
                      : _save,
                  child: _saving
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('存下'),
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: thread == null || path.isEmpty
              ? snapshot.hasError
                    ? const Center(child: Text('这条脉络暂时无法读取'))
                    : const Center(child: CircularProgressIndicator())
              : SafeArea(
                  top: false,
                  child: _WritingBody(
                    path: path,
                    currentParentId: _parentMessageId,
                    contextExpanded: _contextExpanded,
                    expandedMessages: _expandedMessages,
                    onToggleMessage: (messageId) => setState(() {
                      if (!_expandedMessages.add(messageId)) {
                        _expandedMessages.remove(messageId);
                      }
                    }),
                    onSwitchParent: _switchParent,
                    controller: _bodyController,
                    focusNode: _bodyFocus,
                    scrollController: _scrollController,
                    loadingDraft: _loadingDraft,
                  ),
                ),
        );
      },
    );
  }
}

class _WritingBody extends StatelessWidget {
  const _WritingBody({
    required this.path,
    required this.currentParentId,
    required this.contextExpanded,
    required this.expandedMessages,
    required this.onToggleMessage,
    required this.onSwitchParent,
    required this.controller,
    required this.focusNode,
    required this.scrollController,
    required this.loadingDraft,
  });

  final List<LetterMessage> path;
  final String currentParentId;
  final bool contextExpanded;
  final Set<String> expandedMessages;
  final ValueChanged<String> onToggleMessage;
  final ValueChanged<String> onSwitchParent;
  final TextEditingController controller;
  final FocusNode focusNode;
  final ScrollController scrollController;
  final bool loadingDraft;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final contextHeight = contextExpanded
            ? constraints.maxHeight * 0.54
            : 0.0;
        return Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              height: contextHeight,
              clipBehavior: Clip.hardEdge,
              decoration: const BoxDecoration(),
              child: _ContextList(
                path: path,
                currentParentId: currentParentId,
                expandedMessages: expandedMessages,
                onToggleMessage: onToggleMessage,
                onSwitchParent: onSwitchParent,
                scrollController: scrollController,
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: contextExpanded ? 1 : 0,
              color: AppColors.line,
            ),
            Expanded(
              child: _WritingEditor(
                controller: controller,
                focusNode: focusNode,
                loadingDraft: loadingDraft,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ContextList extends StatelessWidget {
  const _ContextList({
    required this.path,
    required this.currentParentId,
    required this.expandedMessages,
    required this.onToggleMessage,
    required this.onSwitchParent,
    required this.scrollController,
  });

  final List<LetterMessage> path;
  final String currentParentId;
  final Set<String> expandedMessages;
  final ValueChanged<String> onToggleMessage;
  final ValueChanged<String> onSwitchParent;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: DecoratedBox(
              decoration: const BoxDecoration(
                border: Border(
                  left: BorderSide(color: AppColors.primary, width: 2),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.only(left: 14),
                child: Column(
                  children: [
                    for (var index = 0; index < path.length; index++) ...[
                      _ContextMessage(
                        message: path[index],
                        isCurrent: path[index].id == currentParentId,
                        expanded: expandedMessages.contains(path[index].id),
                        onToggle: () => onToggleMessage(path[index].id),
                        onContinueFromHere: () =>
                            onSwitchParent(path[index].id),
                      ),
                      if (index != path.length - 1)
                        const Divider(height: 28, endIndent: 8),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ContextMessage extends StatelessWidget {
  const _ContextMessage({
    required this.message,
    required this.isCurrent,
    required this.expanded,
    required this.onToggle,
    required this.onContinueFromHere,
  });

  final LetterMessage message;
  final bool isCurrent;
  final bool expanded;
  final VoidCallback onToggle;
  final VoidCallback onContinueFromHere;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                formatMessageDate(message.createdAt),
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: isCurrent ? AppColors.primary : AppColors.mutedInk,
                  fontWeight: isCurrent ? FontWeight.w600 : null,
                ),
              ),
            ),
            MessageSyncStatus(message: message),
            if (!isCurrent && !message.isDeleted)
              IconButton(
                onPressed: onContinueFromHere,
                tooltip: '从这里续写',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.edit_outlined, size: 19),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (message.isDeleted)
          Text(
            '已删除的记录',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.mutedInk,
              fontStyle: FontStyle.italic,
            ),
          )
        else
          _CollapsibleBody(
            body: message.body,
            expanded: expanded,
            onToggle: onToggle,
          ),
      ],
    );
  }
}

class _CollapsibleBody extends StatelessWidget {
  const _CollapsibleBody({
    required this.body,
    required this.expanded,
    required this.onToggle,
  });

  final String body;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyLarge!;
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: body, style: style),
          maxLines: 5,
          textDirection: Directionality.of(context),
        )..layout(maxWidth: constraints.maxWidth);
        final canCollapse = painter.didExceedMaxLines;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SelectionArea(
              child: Text(
                body,
                maxLines: expanded ? null : 5,
                overflow: expanded ? null : TextOverflow.ellipsis,
                style: style,
              ),
            ),
            if (canCollapse || expanded)
              TextButton(
                onPressed: onToggle,
                child: Text(expanded ? '收起' : '展开'),
              ),
          ],
        );
      },
    );
  }
}

class _WritingEditor extends StatelessWidget {
  const _WritingEditor({
    required this.controller,
    required this.focusNode,
    required this.loadingDraft,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool loadingDraft;

  @override
  Widget build(BuildContext context) {
    return ConstrainedPage(
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        enabled: !loadingDraft,
        expands: true,
        maxLines: null,
        keyboardType: TextInputType.multiline,
        textCapitalization: TextCapitalization.sentences,
        textAlignVertical: TextAlignVertical.top,
        style: Theme.of(context).textTheme.bodyLarge,
        decoration: const InputDecoration(
          hintText: '写下此刻的想法……',
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 18),
        ),
      ),
    );
  }
}
