import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models.dart';

class MessageSyncStatus extends StatelessWidget {
  const MessageSyncStatus({super.key, required this.message});

  final LetterMessage message;

  @override
  Widget build(BuildContext context) {
    final status = switch (message.syncState) {
      MessageSyncState.localOnly || MessageSyncState.synced => null,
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
      MessageSyncState.failed => (Icons.error_outline, '存入失败', AppColors.warm),
    };
    if (status == null) return const SizedBox.shrink();
    final (icon, label, color) = status;

    return Tooltip(
      message: message.lastSyncError ?? label,
      child: Icon(icon, size: 16, color: color),
    );
  }
}
