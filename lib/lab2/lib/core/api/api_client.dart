import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient(
    this._client,
    this._store, {
    required this.host,
    this.withToken = true,
    this.timeout = const Duration(seconds: 10),
  });

  factory ApiClient.live(
    SecureStore store, {
    required String host,
    bool withToken = true,
  }) => ApiClient(http.Client(), store, host: host, withToken: withToken);

  final http.Client _client;
  final SecureStore _store;
  final String host;
  final bool withToken;
  final Duration timeout;

  Future<Map<String, String>> _headers() async => {
    'Accept': 'application/json',
    if (withToken)
      if (await _store.readToken() case final t?) 'Authorization': 'Bearer $t',
  };

  Future<dynamic> get(Uri uri) async {
    final headers = await _headers();
    final r = await _send(() => _client.get(uri, headers: headers));
    _check(r);
    return _decode(r);
  }

  Future<dynamic> post(Uri uri, Object? body) async {
    final r = await _write(
      (headers) => _client.post(uri, headers: headers, body: jsonEncode(body)),
    );
    _expect(r, const [201]);
    return _decode(r);
  }

  Future<dynamic> put(Uri uri, Object? body) async {
    final r = await _write(
      (headers) => _client.put(uri, headers: headers, body: jsonEncode(body)),
    );
    _expect(r, const [200]);
    return _decode(r);
  }

  Future<void> delete(Uri uri) async {
    final headers = await _headers();
    final r = await _send(() => _client.delete(uri, headers: headers));
    _expect(r, const [200, 204]);
  }

  Future<http.Response> _write(
    Future<http.Response> Function(Map<String, String> headers) call,
  ) async {
    final headers = {...await _headers(), 'Content-Type': 'application/json'};
    return _send(() => call(headers));
  }

  Future<http.Response> _send(Future<http.Response> Function() call) async {
    final watch = Stopwatch()..start();
    try {
      final r = await call().timeout(timeout);
      if (kDebugMode) {
        log(
          '${r.request?.method} ${r.request?.url.path} ${r.statusCode} '
          '${watch.elapsedMilliseconds} ms',
          name: 'api',
        );
      }
      return r;
    } on SocketException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    }
  }

  void _check(http.Response r) {
    final s = r.statusCode;
    if (s == 401) throw const UnauthorizedException();
    if (s == 404) throw const NotFoundException();
    if (s >= 500) throw ServerException(s);
    if (s >= 400) throw ClientErrorException(s);
  }

  void _expect(http.Response r, List<int> ok) {
    _check(r);
    if (!ok.contains(r.statusCode)) {
      throw BadResponseException('status ${r.statusCode}');
    }
  }

  dynamic _decode(http.Response r) {
    try {
      return jsonDecode(r.body);
    } on FormatException catch (e) {
      throw BadResponseException(e.message);
    }
  }
}
