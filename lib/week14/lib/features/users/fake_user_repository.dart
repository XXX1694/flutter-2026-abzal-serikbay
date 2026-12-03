import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

class FakeUserRepository implements UserRepository {
  FakeUserRepository({this.fail = false});

  final bool fail;

  User _user(int id, String name) => User(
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

  @override
  Future<UsersResult> getAll() async {
    if (fail) throw const NoConnectionException();
    return (items: [_user(1, 'Leanne'), _user(2, 'Ervin')], fromCache: false);
  }

  @override
  Future<User> getById(int id) async => _user(id, 'User $id');

  @override
  Future<User> create(User draft) async => draft;
}
