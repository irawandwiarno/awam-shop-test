import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import '../errors/failures.dart';

class HttpClient {
  final http.Client _client;
  HttpClient({http.Client? client}) : _client = client ?? http.Client();

  Uri _uri(String path, [Map<String, String>? params]) =>
      Uri.parse('${ApiConstants.baseUrl}$path')
          .replace(queryParameters: params);

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? queryParams,
  }) async {
    try {
      final res = await _client.get(_uri(path, queryParams), headers: {
        'Content-Type': 'application/json'
      }).timeout(const Duration(seconds: 15));
      return _handleResponse(res);
    } on SocketException {
      throw const NetworkFailure();
    } on HttpException {
      throw const ServerFailure();
    }
  }

  Future<List<dynamic>> getList(
      String path, {
        Map<String, String>? queryParams,
      }) async {
    try {
      final res = await _client
          .get(
        _uri(path, queryParams),
        headers: {'Content-Type': 'application/json'},
      )
          .timeout(const Duration(seconds: 15));

      if (res.statusCode >= 200 && res.statusCode < 300) {
        final data = jsonDecode(res.body);

        return List<dynamic>.from(data);
      } else if (res.statusCode == 404) {
        throw const NotFoundFailure();
      } else {
        throw ServerFailure('Server returned ${res.statusCode}');
      }
    } on SocketException {
      throw const NetworkFailure();
    } on HttpException {
      throw const ServerFailure();
    }
  }

  Future<Map<String, dynamic>> post(
    String path, {
    required Map<String, dynamic> body,
  }) async {
    try {
      final res = await _client
          .post(_uri(path),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode(body))
          .timeout(const Duration(seconds: 15));
      return _handleResponse(res);
    } on SocketException {
      throw const NetworkFailure();
    }
  }

  Future<Map<String, dynamic>> put(
    String path, {
    required Map<String, dynamic> body,
  }) async {
    try {
      final res = await _client
          .put(_uri(path),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode(body))
          .timeout(const Duration(seconds: 15));
      return _handleResponse(res);
    } on SocketException {
      throw const NetworkFailure();
    }
  }

  Future<Map<String, dynamic>> delete(String path) async {
    try {
      final res = await _client.delete(_uri(path), headers: {
        'Content-Type': 'application/json'
      }).timeout(const Duration(seconds: 15));
      return _handleResponse(res);
    } on SocketException {
      throw const NetworkFailure();
    }
  }

  Map<String, dynamic> _handleResponse(http.Response res) {
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    } else if (res.statusCode == 404) {
      throw const NotFoundFailure();
    } else {
      throw ServerFailure('Server returned ${res.statusCode}');
    }
  }
}
