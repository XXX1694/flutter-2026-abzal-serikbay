import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'user.dart';

class UsersCache {
  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/users.json');
  }

  Future<void> save(List<User> users) async {
    final f = await _file();
    await f.writeAsString(jsonEncode([for (final u in users) u.toJson()]));
  }

  Future<List<User>?> load() async {
    final f = await _file();
    if (!await f.exists()) return null;
    final json = jsonDecode(await f.readAsString()) as List<dynamic>;
    return [for (final u in json) User.fromJson(u as Map<String, dynamic>)];
  }
}
