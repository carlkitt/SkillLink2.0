class PhoneValidator {
  static String? validate(String input) {
    final normalized = input.trim();
    if (normalized.isEmpty) {
      return 'Enter a phone number.';
    }

    if (!RegExp(r'^\+?\d+$').hasMatch(normalized)) {
      return 'Use a valid Philippine mobile number.';
    }

    final withoutPlus = normalized.startsWith('+')
        ? normalized.substring(1)
        : normalized;

    if (withoutPlus.length == 12 && withoutPlus.startsWith('63')) {
      final mobile = withoutPlus.substring(2);
      if (!mobile.startsWith('9') || mobile.length != 10) {
        return 'Use a valid Philippine mobile number.';
      }
      return null;
    }

    if (withoutPlus.length == 11 && withoutPlus.startsWith('09')) {
      return null;
    }

    return 'Use a valid Philippine mobile number.';
  }
}
