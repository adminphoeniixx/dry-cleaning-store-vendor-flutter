import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../core/api_constants.dart';
import '../core/api_exception.dart';

class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;
  String? token;
  static const _tag = 'SELLER_API';

  void _debug(String message) {
    if (kDebugMode) debugPrint('[$_tag] $message');
  }

  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      _request('GET', path, query: query);
  Future<dynamic> post(String path, [Map<String, dynamic>? body]) =>
      _request('POST', path, body: body);
  Future<dynamic> put(String path, [Map<String, dynamic>? body]) =>
      _request('PUT', path, body: body);
  Future<dynamic> delete(String path, [Map<String, dynamic>? body]) =>
      _request('DELETE', path, body: body);

  Future<dynamic> _request(
    String method,

    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}$path')
        .replace(queryParameters: query);
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (token?.isNotEmpty == true) headers['Authorization'] = 'Bearer $token';
    try {
      final request = http.Request(method, uri)..headers.addAll(headers);
      if (body != null) request.body = jsonEncode(body);
      _debug('REQUEST $method $uri');
      // Never write credentials, OTPs, or customer data to device logs.
      _debug('Authenticated request: ${token?.isNotEmpty == true}');
      final streamed = await _client
          .send(request)
          .timeout(const Duration(seconds: 25));
      final response = await http.Response.fromStream(streamed);
      _debug('RESPONSE ${response.statusCode} $method $uri');
      final decoded = response.body.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return decoded;
      }
      final map = decoded is Map<String, dynamic>
          ? decoded
          : <String, dynamic>{};
      final errors = map['errors'] is Map
          ? Map<String, dynamic>.from(map['errors'])
          : <String, dynamic>{};
      final firstError = errors.values
          .whereType<List>()
          .expand((e) => e)
          .cast<dynamic>()
          .firstOrNull
          ?.toString();
      throw ApiException(
        firstError ??
            map['message']?.toString() ??
            'Request failed (${response.statusCode})',
        statusCode: response.statusCode,
        errors: errors,
        data: map,
      );
    } on ApiException {
      rethrow;
    } on FormatException {
      throw ApiException('The server returned an invalid response.');
    } on Exception catch (error) {
      _debug('NETWORK ERROR $method $uri: $error');
      throw ApiException(
        'Could not reach the server. Please check your internet connection.',
      );
    }
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
