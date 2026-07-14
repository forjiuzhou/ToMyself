import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models.dart';

class MessageSyncStatus extends StatelessWidget {
  const MessageSyncStatus({super.key, required this.message});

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
