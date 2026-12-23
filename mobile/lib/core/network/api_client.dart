import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:bimbingan_online/core/config/app_config.dart';
import 'package:bimbingan_online/core/network/api_exception.dart';
import 'package:http/http.dart' as http;

typedef TokenProvider = Future<String?> Function();

class DownloadedFile {
  const DownloadedFile(this.bytes, this.fileName, this.contentType);
  final Uint8List bytes;
  final String fileName;
  final String? contentType;
}

/// Satu pintu semua request ke Laravel: base URL, Bearer Firebase ID Token, JSON, error, timeout, unggah dan unduh file.
class ApiClient {
  ApiClient({required this.tokenProvider, http.Client? client}) : _client = client ?? http.Client();

  final TokenProvider tokenProvider;
  final http.Client _client;

  /// Dipanggil saat backend membalas 401 pada request bertoken.
  void Function()? onUnauthorized;

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final params = <String, String>{};
    query?.forEach((key, value) {
      if (value != null && '$value'.isNotEmpty) params[key] = '$value';
    });
    final uri = Uri.parse('${AppConfig.baseUrl}$path');
    return params.isEmpty ? uri : uri.replace(queryParameters: params);
  }

  Future<Map<String, String>> _headers({bool json = false, bool auth = true}) async {
    final headers = <String, String>{'Accept': 'application/json'};
    if (json) headers['Content-Type'] = 'application/json';
    if (auth) {
      final token = await tokenProvider();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Future<Map<String, dynamic>> get(String path, {Map<String, dynamic>? query}) => _request('GET', path, query: query);

  Future<Map<String, dynamic>> post(String path, {Object? body, bool auth = true}) =>
      _request('POST', path, body: body, auth: auth);

  Future<Map<String, dynamic>> put(String path, {Object? body}) => _request('PUT', path, body: body);

  Future<Map<String, dynamic>> patch(String path, {Object? body}) => _request('PATCH', path, body: body);

  Future<Map<String, dynamic>> delete(String path, {Object? body}) => _request('DELETE', path, body: body);

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Object? body,
    bool auth = true,
  }) async {
    final request = http.Request(method, _uri(path, query));
    request.headers.addAll(await _headers(json: body != null, auth: auth));
    if (body != null) request.body = jsonEncode(body);
    final res = await _send(() async => http.Response.fromStream(await _client.send(request).timeout(AppConfig.timeout)), notify: auth);
    return _decode(res);
  }

  /// Unggah multipart. [files] berisi pasangan nama field dan path file lokal.
  Future<Map<String, dynamic>> multipart(
    String path, {
    String method = 'POST',
    Map<String, String> fields = const {},
    Map<String, String> files = const {},
  }) async {
    final request = http.MultipartRequest(method, _uri(path));
    request.headers.addAll(await _headers());
    request.fields.addAll(fields);
    for (final entry in files.entries) {
      request.files.add(await http.MultipartFile.fromPath(entry.key, entry.value));
    }
    final res = await _send(() async => http.Response.fromStream(await _client.send(request).timeout(AppConfig.uploadTimeout)));
    return _decode(res);
  }

  /// Unduh file dari path API (contoh /materials/3/download) atau URL penuh dari field file_url.
  Future<DownloadedFile> download(String pathOrUrl) async {
    final uri = pathOrUrl.startsWith('http') ? Uri.parse(_normalizeUrl(pathOrUrl)) : _uri(pathOrUrl);
    final headers = await _headers();
    final res = await _send(() => _client.get(uri, headers: headers).timeout(AppConfig.uploadTimeout));
    if (res.statusCode < 200 || res.statusCode >= 300) _decode(res);

    final disposition = res.headers['content-disposition'] ?? '';
    final match = RegExp('filename\\*?=(?:UTF-8\'\')?"?([^";]+)"?', caseSensitive: false).firstMatch(disposition);
    final name = match != null ? Uri.decodeComponent(match.group(1)!) : uri.pathSegments.last;
    return DownloadedFile(res.bodyBytes, name, res.headers['content-type']);
  }

  /// Backend membentuk file_url dari host request. Pakai host yang sama dengan base URL aplikasi.
  String _normalizeUrl(String url) {
    final i = url.indexOf('/api/');
    return i < 0 ? url : '${AppConfig.baseUrl}${url.substring(i + 4)}';
  }

  Future<http.Response> _send(Future<http.Response> Function() call, {bool notify = true}) async {
    try {
      final res = await call();
      if (res.statusCode == 401 && notify) onUnauthorized?.call();
      return res;
    } on TimeoutException {
      throw const ApiException('Server tidak merespons. Periksa koneksi lalu coba lagi.');
    } on SocketException {
      throw const ApiException('Tidak dapat terhubung ke server. Periksa koneksi internet.');
    } on http.ClientException {
      throw const ApiException('Tidak dapat terhubung ke server. Periksa koneksi internet.');
    }
  }

  Map<String, dynamic> _decode(http.Response res) {
    Map<String, dynamic>? json;
    final text = utf8.decode(res.bodyBytes);
    if (text.isNotEmpty) {
      try {
        final decoded = jsonDecode(text);
        if (decoded is Map<String, dynamic>) json = decoded;
      } catch (_) {
        json = null;
      }
    }
    if (res.statusCode >= 200 && res.statusCode < 300) return json ?? <String, dynamic>{};
    throw ApiException.fromResponse(res.statusCode, json);
  }
}
