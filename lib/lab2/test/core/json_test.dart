import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/json.dart';

void main() {
  test('read returns a value of the right type, nullable allowed', () {
    final json = {'a': 1, 'b': null};
    expect(read<num>(json, 'a'), 1);
    expect(read<String?>(json, 'b'), isNull);
    expect(read<String?>(json, 'missing'), isNull);
  });

  test('read names the field when the type is wrong', () {
    expect(
      () => read<String>({'a': 1}, 'a'),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('"a"'),
        ),
      ),
    );
  });
}
