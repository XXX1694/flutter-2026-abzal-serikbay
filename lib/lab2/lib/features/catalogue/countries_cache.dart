import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'country.dart';

class CountriesCache {
  CountriesCache({Future<Directory> Function()? directory})
    : _directory = directory ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _directory;

  Future<File> _file() async {
    final dir = await _directory();
    return File('${dir.path}/countries.json');
  }

  Future<void> save(List<Country> items) async {
    final f = await _file();
    await f.writeAsString(jsonEncode([for (final c in items) c.toJson()]));
  }

  Future<List<Country>?> load() async {
    final f = await _file();
    if (!await f.exists()) return null;
    try {
      final json = jsonDecode(await f.readAsString()) as List<dynamic>;
      return [
        for (final c in json) Country.fromJson(c as Map<String, dynamic>),
      ];
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }
}
