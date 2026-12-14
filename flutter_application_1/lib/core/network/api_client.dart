import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

/// Custom exception for API errors with Lao-friendly messages
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  const ApiException(this.message, {this.statusCode, this.data});

  @override
  String toString() => message;
}

/// Centralized HTTP REST API Client with token management and error handling
class ApiClient {
  final http.Client _httpClient;
  String? _authToken;

  ApiClient({http.Client? httpClient})
      : _httpClient = httpClient ?? http.Client();

  void setAuthToken(String? token) {
    _authToken = token;
  }

  String? get authToken => _authToken;

  Map<String, String> _buildHeaders({Map<String, String>? extraHeaders}) {
    final headers = <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Accept': 'application/json',
    };
    if (_authToken != null && _authToken!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_authToken';
    }
    if (extraHeaders != null) {
      headers.addAll(extraHeaders);
    }
    return headers;
  }

  Uri _buildUri(String endpoint, [Map<String, dynamic>? queryParameters]) {
    final cleanBase = ApiConfig.baseUrl.endsWith('/')
        ? ApiConfig.baseUrl.substring(0, ApiConfig.baseUrl.length - 1)
        : ApiConfig.baseUrl;
    final cleanEndpoint =
        endpoint.startsWith('/') ? endpoint : '/$endpoint';
    final uri = Uri.parse('$cleanBase$cleanEndpoint');
    if (queryParameters != null && queryParameters.isNotEmpty) {
      final stringParams = queryParameters.map(
        (key, value) => MapEntry(key, value?.toString() ?? ''),
      );
      return uri.replace(queryParameters: stringParams);
    }
    return uri;
  }

  Future<Map<String, dynamic>> get(
    String endpoint, {
    Map<String, dynamic>? queryParams,
  }) async {
    try {
      final response = await _httpClient
          .get(
            _buildUri(endpoint, queryParams),
            headers: _buildHeaders(),
          )
          .timeout(ApiConfig.timeout);
      return _processResponse(response);
    } on SocketException {
      throw const ApiException(
        'ບໍ່ສາມາດເຊື່ອມຕໍ່ເຊີບເວີໄດ້ ກະລຸນາוריກວດສອບອິນເຕີເນັດຂອງທ່ານ',
      );
    } on TimeoutException {
      throw const ApiException(
        'ການເຊື່ອມຕໍ່ໃຊ້ເວລາດົນເກີນໄປ ກະລຸນາລອງໃໝ່ອີກຄັ້ງ',
      );
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('ເກີດຂໍ້ຜິດພາດໃນການດຶງຂໍ້ມູນ: $e');
    }
  }

  Future<Map<String, dynamic>> post(
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    try {
      final response = await _httpClient
          .post(
            _buildUri(endpoint),
            headers: _buildHeaders(),
            body: jsonEncode(body ?? {}),
          )
          .timeout(ApiConfig.timeout);
      return _processResponse(response);
    } on SocketException {
      throw const ApiException(
        'ບໍ່ສາມາດເຊື່ອມຕໍ່ເຊີບເວີໄດ້ ກະລຸນາກວດສອບອິນເຕີເນັດ',
      );
    } on TimeoutException {
      throw const ApiException(
        'ການເຊື່ອມຕໍ່ໃຊ້ເວລາດົນເກີນໄປ ກະລຸນາລອງໃໝ່ອີກຄັ້ງ',
      );
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('ເກີດຂໍ້ຜິດພາດໃນການສົ່ງຂໍ້ມູນ: $e');
    }
  }

  Future<Map<String, dynamic>> put(
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    try {
      final response = await _httpClient
          .put(
            _buildUri(endpoint),
            headers: _buildHeaders(),
            body: jsonEncode(body ?? {}),
          )
          .timeout(ApiConfig.timeout);
      return _processResponse(response);
    } on SocketException {
      throw const ApiException(
        'ບໍ່ສາມາດເຊື່ອມຕໍ່ເຊີບເວີໄດ້ ກະລຸນາກວດສອບອິນເຕີເນັດ',
      );
    } on TimeoutException {
      throw const ApiException(
        'ການເຊື່ອມຕໍ່ໃຊ້ເວລາດົນເກີນໄປ ກະລຸນາລອງໃໝ່ອີກຄັ້ງ',
      );
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('ເກີດຂໍ້ຜິດພາດໃນການອັບເດດຂໍ້ມູນ: $e');
    }
  }

  Map<String, dynamic> _processResponse(http.Response response) {
    final statusCode = response.statusCode;
    Map<String, dynamic> decoded;
    try {
      final raw = jsonDecode(utf8.decode(response.bodyBytes));
      if (raw is Map<String, dynamic>) {
        decoded = raw;
      } else {
        decoded = {'data': raw};
      }
    } catch (_) {
      throw ApiException(
        'ຮູບແບບຂໍ້ມູນຈາກເຊີບເວີບໍ່ຖືກຕ້ອງ (HTTP $statusCode)',
        statusCode: statusCode,
      );
    }

    if (statusCode >= 200 && statusCode < 300) {
      return decoded;
    }

    final errorMessage = decoded['message']?.toString() ??
        decoded['error']?.toString() ??
        'ເກີດຂໍ້ຜິດພາດຈາກເຊີບເວີ (ລະຫັດ $statusCode)';
    throw ApiException(errorMessage, statusCode: statusCode, data: decoded);
  }
}
