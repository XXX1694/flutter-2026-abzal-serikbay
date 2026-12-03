import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/features/users/user.dart';

Map<String, dynamic> userJson() => {
  'id': 1,
  'name': 'Leanne Graham',
  'username': 'Bret',
  'email': 'Sincere@april.biz',
  'address': {
    'street': 'Kulas Light',
    'suite': 'Apt. 556',
    'city': 'Gwenborough',
    'zipcode': '92998-3874',
    'geo': {'lat': '-37.3159', 'lng': '81.1496'},
  },
  'phone': '1-770-736-8031 x56442',
  'website': 'hildegard.org',
  'company': {'name': 'Romaguera-Crona', 'catchPhrase': 'Multi-layered'},
};

void main() {
  test('fromJson parses the user', () {
    final u = User.fromJson(userJson());
    expect(u.name, 'Leanne Graham');
    expect(u.address.city, 'Gwenborough');
    expect(u.address.geo.lat, -37.3159);
  });

  test('fromJson with a string id throws TypeError', () {
    final json = userJson()..['id'] = '1';
    expect(() => User.fromJson(json), throwsA(isA<TypeError>()));
  });

  test('Geo.fromJson with a number lat throws TypeError', () {
    expect(
      () => Geo.fromJson({'lat': -37.3159, 'lng': '81.1496'}),
      throwsA(isA<TypeError>()),
    );
  });
}
