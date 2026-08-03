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
