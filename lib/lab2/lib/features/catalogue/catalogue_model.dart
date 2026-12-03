import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'catalogue_repository.dart';
import 'country.dart';

class CatalogueModel extends ChangeNotifier {
  CatalogueModel(this._repo, {this.region = 'Europe'});

  final CatalogueRepository _repo;

  List<Country> items = const [];
  ApiException? error;
  bool loading = false;
  bool fromCache = false;
  String query = '';
  String region;

  int _request = 0;
  bool _disposed = false;

  Future<void> load() async {
    final id = ++_request;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final r = await _repo.search(
        query: query,
        region: region == 'All' ? null : region,
      );
      if (id != _request) return;
      items = r.items;
      fromCache = r.fromCache;
    } on ApiException catch (e) {
      if (id == _request) error = e;
    } finally {
      if (id == _request) {
        loading = false;
        notifyListeners();
      }
    }
  }

  Future<void> search(String text) {
    query = text.trim();
    return load();
  }

  Future<void> setRegion(String value) {
    region = value;
    return load();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
