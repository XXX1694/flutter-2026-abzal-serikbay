import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/user_repository.dart';

User fakeUser(int id, String name) => User(
  id: id,
  name: name,
  username: 'u$id',
  email: 'u$id@mail.com',
  phone: '1-770-736-8031',
  address: const Address(
    street: 'Kulas Light',
    suite: 'Apt. 556',
    city: 'Gwenborough',
    zipcode: '92998-3874',
    geo: Geo(lat: -37.3159, lng: 81.1496),
  ),
  company: (name: 'Romaguera', catchPhrase: 'Multi-layered'),
);

class FakeUserRepository implements UserRepository {
  FakeUserRepository({this.fail = false, this.delay = Duration.zero});

  final bool fail;
  final Duration delay;

  @override
  Future<UsersResult> getAll() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
    return (
      items: [fakeUser(1, 'Leanne'), fakeUser(2, 'Ervin')],
      fromCache: false,
    );
  }

  @override
  Future<User> getById(int id) async {
    if (fail) throw const NoConnectionException();
    return fakeUser(id, 'User $id');
  }

  @override
  Future<User> create(User draft) async {
    if (fail) throw const NoConnectionException();
    return draft;
  }
}
