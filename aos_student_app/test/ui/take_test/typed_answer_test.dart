// AOS26: the number pad's typing rules.

import 'package:aos_student_app/ui/take_test/view_models/typed_answer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  String type(String keys) =>
      keys.split('').fold(const TypedAnswer(), (typed, key) => typed.press(key)).text;

  test('digits and one point', () {
    expect(type('72'), '72');
    expect(type('07'), '7');
    expect(type('.5'), '0.5');
    expect(type('1.2.5'), '1.25');
  });

  test('stops at what the server can keep', () {
    expect(type('1234567890'), '123456789');
    expect(type('1.23456'), '1.2345');
  });

  test('delete and the value', () {
    expect(const TypedAnswer('12').backspace().text, '1');
    expect(const TypedAnswer().backspace().text, '');
    expect(const TypedAnswer().value, isNull);
    expect(const TypedAnswer('12.').value, 12);
  });
}
