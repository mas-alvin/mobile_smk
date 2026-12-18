import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Pengecualian ketika server SMK Pro tidak dapat dijangkau (mode offline).
class SmkApiConnectionException implements Exception {
  SmkApiConnectionException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Pengecualian ketika kredensial atau permintaan ditolak oleh server SMK Pro.
class SmkApiResponseException implements Exception {
  SmkApiResponseException(this.statusCode, this.message);
  final int statusCode;
  final String message;

  @override
  String toString() => message;
}

/// Klien HTTP ringan untuk berkomunikasi dengan backend Laravel smk-pro (`/api/mobile/v1/...`).
class SmkApiService {
  SmkApiService({
    String? baseUrl,
    this.connectTimeout = const Duration(seconds: 3),
    this.requestTimeout = const Duration(seconds: 6),
  }) : _baseUrl = normalizeBaseUrl(baseUrl ?? defaultBaseUrl);

  static String get defaultBaseUrl =>
      Platform.isAndroid ? 'http://10.0.2.2:5253' : 'http://localhost:5253';

  String _baseUrl;
  final Duration connectTimeout;
  final Duration requestTimeout;

  String get baseUrl => _baseUrl;

  set baseUrl(String value) {
    _baseUrl = normalizeBaseUrl(value);
  }

  static String normalizeBaseUrl(String raw) {
    var clean = raw.trim();
    if (clean.isEmpty) return defaultBaseUrl;
    if (!clean.startsWith('http://') && !clean.startsWith('https://')) {
      clean = 'http://$clean';
    }
    while (clean.endsWith('/')) {
      clean = clean.substring(0, clean.length - 1);
    }
    return clean;
  }

  Future<Map<String, dynamic>> login({
    required String identifier,
    required String password,
  }) {
    return _request(
      method: 'POST',
      path: '/api/mobile/v1/auth/login',
      body: {
        'identifier': identifier,
        'password': password,
      },
    );
  }

  Future<Map<String, dynamic>> loginWithGoogle({String? email}) {
    return _request(
      method: 'POST',
      path: '/api/mobile/v1/auth/login',
      body: {
        'provider': 'google',
        'email': ?(email != null && email.trim().isNotEmpty ? email.trim() : null),
      },
    );
  }

  Future<Map<String, dynamic>> fetchPortal({required String token}) {
    return _request(
      method: 'GET',
      path: '/api/mobile/v1/portal',
      token: token,
    );
  }

  Future<Map<String, dynamic>> submitPermission({
    required String token,
    int? permissionTypeId,
    required String typeName,
    required String startDate,
    required String endDate,
    required String reason,
    String? attachmentName,
  }) {
    return _request(
      method: 'POST',
      path: '/api/mobile/v1/permissions',
      token: token,
      body: {
        'permission_type_id': ?permissionTypeId,
        'type_name': typeName,
        'start_date': startDate,
        'end_date': endDate,
        'reason': reason,
        'attachment_name': ?(attachmentName != null && attachmentName.trim().isNotEmpty
            ? attachmentName.trim()
            : null),
      },
    );
  }

  Future<Map<String, dynamic>> askAgent({
    required String token,
    required String query,
  }) {
    return _request(
      method: 'POST',
      path: '/api/mobile/v1/agent/ask',
      token: token,
      body: {'query': query},
    );
  }

  Future<Map<String, dynamic>> confirmNotification({
    required String token,
    required String id,
  }) {
    return _request(
      method: 'POST',
      path: '/api/mobile/v1/notifications/$id/confirm',
      token: token,
      body: const {},
    );
  }

  Future<Map<String, dynamic>> _request({
    required String method,
    required String path,
    String? token,
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('$_baseUrl$path');
    final client = HttpClient()..connectionTimeout = connectTimeout;

    try {
      final req = await client.openUrl(method, uri).timeout(requestTimeout);
      req.headers.set(HttpHeaders.acceptHeader, 'application/json');
      req.headers.set(
        HttpHeaders.contentTypeHeader,
        'application/json; charset=utf-8',
      );
      if (token != null && token.isNotEmpty) {
        req.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      }
      if (body != null) {
        req.add(utf8.encode(jsonEncode(body)));
      }

      final res = await req.close().timeout(requestTimeout);
      final rawBody = await utf8.decoder.bind(res).join().timeout(requestTimeout);
      Map<String, dynamic> decoded = const {};
      if (rawBody.trim().isNotEmpty) {
        final dynamic parsed = jsonDecode(rawBody);
        if (parsed is Map<String, dynamic>) {
          decoded = parsed;
        }
      }

      if (res.statusCode >= 200 && res.statusCode < 300) {
        return decoded;
      }

      final msg = decoded['message']?.toString().trim();
      if (decoded.isEmpty &&
          (res.statusCode == 400 || res.statusCode >= 502)) {
        throw SmkApiConnectionException(
          'Server SMK Pro tidak terjangkau (HTTP ${res.statusCode}).',
        );
      }
      throw SmkApiResponseException(
        res.statusCode,
        (msg != null && msg.isNotEmpty)
            ? msg
            : 'Permintaan gagal (HTTP ${res.statusCode}).',
      );
    } on SmkApiResponseException {
      rethrow;
    } on TimeoutException {
      throw SmkApiConnectionException(
        'Waktu koneksi ke server SMK Pro ($_baseUrl) habis.',
      );
    } on SocketException catch (e) {
      throw SmkApiConnectionException(
        'Tidak dapat terhubung ke server $_baseUrl (${e.message}).',
      );
    } on HttpException catch (e) {
      throw SmkApiConnectionException(
        'Gagal terhubung ke server SMK Pro (${e.message}).',
      );
    } on FormatException {
      throw SmkApiConnectionException(
        'Respons server SMK Pro tidak berformat JSON.',
      );
    } finally {
      client.close(force: true);
    }
  }
}
