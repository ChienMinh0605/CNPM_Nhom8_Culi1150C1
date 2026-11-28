import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'config.dart';
import 'session.dart';

/// Một file người dùng chọn để tải lên.
typedef PickedFile = ({String name, Uint8List bytes});

class ApiException implements Exception {
  ApiException(this.statusCode, this.message, [this.code]);

  final int statusCode;
  final String message;

  /// Mã lỗi máy chủ trả (ví dụ INVALID_TOKEN), null nếu không có.
  final String? code;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Câu báo lỗi cho người dùng: lời máy chủ trả về, hoặc lỗi mất kết nối.
String errorText(Object error) => error is ApiException
    ? error.message
    : 'Không kết nối được máy chủ. Kiểm tra mạng rồi thử lại.';

/// Gọi REST API của backend, tự gắn token của [Session] nếu đã đăng nhập.
class ApiClient {
  ApiClient({http.Client? httpClient, String? baseUrl, Session? session})
    : _http = httpClient ?? http.Client(),
      _baseUrl = baseUrl ?? AppConfig.apiBaseUrl,
      _session = session ?? defaultSession;

  final http.Client _http;
  final String _baseUrl;
  final Session _session;

  Map<String, String> get _auth => {
    if (_session.token case final token?) 'Authorization': 'Bearer $token',
  };

  Future<Map<String, dynamic>> getJson(String path) async {
    final response = await _http.get(
      Uri.parse('$_baseUrl$path'),
      headers: _auth,
    );
    return _decode(response);
  }

  /// Nội dung file (ví dụ ảnh hiện vật). Gửi kèm token vì ảnh Nội bộ chỉ
  /// người đăng nhập đúng vai trò mới xem được.
  Future<Uint8List> getBytes(String path) async {
    final response = await _http.get(
      Uri.parse('$_baseUrl$path'),
      headers: _auth,
    );
    if (response.statusCode >= 400) _decode(response);
    return response.bodyBytes;
  }

  /// Gửi [files] dạng multipart, mỗi file một phần tên [field].
  Future<Map<String, dynamic>> sendMultipart(
    String method,
    String path,
    String field,
    List<PickedFile> files,
  ) async {
    final request = http.MultipartRequest(method, Uri.parse('$_baseUrl$path'))
      ..headers.addAll(_auth)
      ..files.addAll([
        for (final file in files)
          http.MultipartFile.fromBytes(field, file.bytes, filename: file.name),
      ]);
    return _decode(await http.Response.fromStream(await _http.send(request)));
  }

  /// POST, PUT, DELETE. Trả về map rỗng khi máy chủ không gửi nội dung (204).
  Future<Map<String, dynamic>> send(
    String method,
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    final request = http.Request(method, Uri.parse('$_baseUrl$path'))
      ..headers.addAll(_auth);
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    return _decode(await http.Response.fromStream(await _http.send(request)));
  }

  Map<String, dynamic> _decode(http.Response response) {
    final body = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    // Token hết hạn, bị khóa hoặc đã đăng xuất ở nơi khác: bỏ phiên, router
    // sẽ đưa về trang đăng nhập nếu trang đang mở cần đăng nhập.
    if (response.statusCode == 401 && _session.token != null) {
      _session.clear();
    }
    if (response.statusCode >= 400) {
      final error = body['error'];
      final message = error is Map<String, dynamic>
          ? (error['message'] as String? ?? 'Lỗi không xác định')
          : 'Lỗi không xác định';
      throw ApiException(
        response.statusCode,
        message,
        error is Map<String, dynamic> ? error['code'] as String? : null,
      );
    }
    return body;
  }
}
