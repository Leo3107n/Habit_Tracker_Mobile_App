extension StringX on String {
  /// Capitalises the first letter.
  String get capitalised =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';

  /// Returns `true` if the string is a valid email address.
  bool get isValidEmail {
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return regex.hasMatch(trim());
  }

  /// Returns `true` if the string has at least [min] characters.
  bool hasMinLength(int min) => trim().length >= min;

  /// Truncates to [maxLength] and appends `…` if needed.
  String truncate(int maxLength) =>
      length <= maxLength ? this : '${substring(0, maxLength)}…';

  /// Removes leading/trailing whitespace and collapses internal runs.
  String get normalised => trim().replaceAll(RegExp(r'\s+'), ' ');
}
