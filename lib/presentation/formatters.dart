String formatRelativeDate(DateTime value) {
  final now = DateTime.now();
  final local = value.toLocal();
  final today = DateTime(now.year, now.month, now.day);
  final date = DateTime(local.year, local.month, local.day);
  final days = today.difference(date).inDays;
  if (days == 0) {
    return '${_two(local.hour)}:${_two(local.minute)}';
  }
  if (days == 1) return '昨天';
  if (local.year == now.year) return '${local.month}月${local.day}日';
  return '${local.year}.${_two(local.month)}.${_two(local.day)}';
}

String formatMessageDate(DateTime value) {
  final local = value.toLocal();
  return '${local.year}.${_two(local.month)}.${_two(local.day)}  '
      '${_two(local.hour)}:${_two(local.minute)}';
}

String _two(int value) => value.toString().padLeft(2, '0');
