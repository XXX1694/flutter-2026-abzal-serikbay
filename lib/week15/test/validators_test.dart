import 'package:flutter_test/flutter_test.dart';
import 'package:interview_day/warmups/form_warmup.dart';

void main() {
  test('name needs two characters', () {
    expect(validateName('A'), isNotNull);
    expect(validateName('Al'), isNull);
  });

  test('email needs @', () {
    expect(validateEmail('abc'), isNotNull);
    expect(validateEmail('a@b.c'), isNull);
  });
}
