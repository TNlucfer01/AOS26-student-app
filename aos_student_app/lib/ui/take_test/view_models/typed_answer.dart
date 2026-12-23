// AOS26: the answer as the student types it on the number pad.

class TypedAnswer {
  const TypedAnswer([this.text = '']);

  final String text;

  // What the server's answer column can hold.
  static const _maxWhole = 9;
  static const _maxDecimals = 4;

  /// The number, or null when nothing is typed.
  double? get value => double.tryParse(text);

  /// [key] is a digit or the point. A key that makes no sense does nothing.
  TypedAnswer press(String key) {
    final point = text.indexOf('.');
    if (key == '.') {
      return point >= 0 ? this : TypedAnswer(text.isEmpty ? '0.' : '$text.');
    }
    if (text == '0') return TypedAnswer(key);
    final full = point < 0 ? text.length >= _maxWhole : text.length - point > _maxDecimals;
    return full ? this : TypedAnswer('$text$key');
  }

  TypedAnswer backspace() => text.isEmpty ? this : TypedAnswer(text.substring(0, text.length - 1));
}
