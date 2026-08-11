String formatCurrency(num value) {
  if (value == 0) {
    return 'Free';
  }

  final formatted = value.toStringAsFixed(0).replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => ',',
  );
  return '₱$formatted';
}

String formatMessageTimestamp(String? isoString) {
  if (isoString == null || isoString.isEmpty) {
    return '';
  }

  final parsed = DateTime.tryParse(isoString);
  if (parsed == null) {
    return isoString;
  }

  final date = parsed.toLocal();
  final now = DateTime.now();
  final sameDay = date.year == now.year && date.month == now.month && date.day == now.day;
  final sameYear = date.year == now.year;

  if (sameDay) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour < 12 ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  if (sameYear) {
    return '$month/$day';
  }

  return '$month/$day/${date.year}';
}
