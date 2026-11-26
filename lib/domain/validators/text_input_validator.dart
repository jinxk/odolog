/// Backs up the input formatter on every free text field: a line break is
/// refused at save and on import.
class TextInputValidator {
  const TextInputValidator._();

  /// Null when [value] is clean, otherwise the reason to report against the
  /// field it came from.
  static String? check(String value) {
    if (value.contains('\n') || value.contains('\r')) {
      return 'Cannot contain a line break.';
    }
    return null;
  }
}
