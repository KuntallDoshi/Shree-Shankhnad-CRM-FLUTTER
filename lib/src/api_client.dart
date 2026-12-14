import 'dart:convert';
import 'dart:typed_data';

import 'package:file_saver/file_saver.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  const ApiException(this.message, [this.statusCode]);
  final String message;
  final int? statusCode;
  @override
  String toString() => message;
}

class ApiPage {
  const ApiPage({
    required this.rows,
    required this.page,
    required this.pages,
    required this.total,
    this.metadata = const {},
  });

  final List<Map<String, dynamic>> rows;
  final int page;
  final int pages;
  final int total;
  final Map<String, dynamic> metadata;
}

class _CachedApiResponse {
  const _CachedApiResponse(this.body, this.expiresAt);
  final Map<String, dynamic> body;
  final DateTime expiresAt;
}

class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://ssapi.avantikainfotech.com/api',
  );

  final http.Client _client;
  final Map<String, _CachedApiResponse> _cache = {};
  final Map<String, Future<Map<String, dynamic>>> _pendingGets = {};
  String? token;
  bool readOnly = false;

  static const int _cacheSeconds = int.fromEnvironment(
    'API_CACHE_SECONDS',
    defaultValue: 30,
  );
  static const Duration _cacheDuration = Duration(seconds: _cacheSeconds);

  Map<String, String> get _headers => {
    'content-type': 'application/json',
    if (token != null) 'authorization': 'Bearer $token',
  };

  Future<Map<String, dynamic>> login(String email, String password) async {
    clearCache();
    final response = await _client.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: _headers,
      body: jsonEncode({'email': email, 'password': password}),
    );
    final body = _decode(response);
    token = body['token'] as String?;
    final meta = body['meta'];
    readOnly = meta is Map && meta['readOnly'] == true;
    return body;
  }

  Future<List<Map<String, dynamic>>> list(
    String resource, {
    String query = '',
    String? status,
    int page = 1,
    int limit = 200,
    Map<String, String> filters = const {},
    bool forceRefresh = false,
  }) async {
    final result = await listPage(
      resource,
      query: query,
      status: status,
      page: page,
      limit: limit,
      filters: filters,
      forceRefresh: forceRefresh,
    );
    return result.rows;
  }

  Future<ApiPage> listPage(
    String resource, {
    String query = '',
    String? status,
    int page = 1,
    int limit = 50,
    Map<String, String> filters = const {},
    bool forceRefresh = false,
  }) async {
    final uri = Uri.parse('$baseUrl/$resource').replace(
      queryParameters: {
        'page': '$page',
        'limit': '$limit',
        if (query.trim().isNotEmpty) 'q': query.trim(),
        if (status != null && status.isNotEmpty) 'status': status,
        ...filters,
      },
    );
    final body = await _getJson(uri, forceRefresh: forceRefresh);
    final rows = body['data'];
    final parsedRows = rows is! List
        ? <Map<String, dynamic>>[]
        : rows
              .whereType<Map>()
              .map((row) => Map<String, dynamic>.from(row))
              .toList();
    final meta = body['meta'];
    final metadata = meta is Map ? meta : const {};
    return ApiPage(
      rows: parsedRows,
      page: int.tryParse('${metadata['page'] ?? page}') ?? page,
      pages: int.tryParse('${metadata['pages'] ?? 1}') ?? 1,
      total:
          int.tryParse('${metadata['total'] ?? parsedRows.length}') ??
          parsedRows.length,
      metadata: Map<String, dynamic>.from(metadata),
    );
  }

  Future<Map<String, dynamic>> get(String path, {bool forceRefresh = false}) =>
      _getJson(Uri.parse('$baseUrl/$path'), forceRefresh: forceRefresh);

  Future<ApiPage> reportPage(
    String report, {
    String query = '',
    int page = 1,
    int limit = 25,
    Map<String, String> filters = const {},
    bool forceRefresh = false,
  }) async {
    final uri = Uri.parse('$baseUrl/reports/$report').replace(
      queryParameters: {
        'page': '$page',
        'limit': '$limit',
        if (query.trim().isNotEmpty) 'q': query.trim(),
        for (final entry in filters.entries)
          if (entry.value.trim().isNotEmpty) entry.key: entry.value,
      },
    );
    final body = await _getJson(uri, forceRefresh: forceRefresh);
    final rows = body['data'];
    final parsedRows = rows is! List
        ? <Map<String, dynamic>>[]
        : rows
              .whereType<Map>()
              .map((row) => Map<String, dynamic>.from(row))
              .toList();
    final meta = body['meta'];
    final metadata = meta is Map
        ? Map<String, dynamic>.from(meta)
        : <String, dynamic>{};
    return ApiPage(
      rows: parsedRows,
      page: int.tryParse('${metadata['page'] ?? page}') ?? page,
      pages: int.tryParse('${metadata['pages'] ?? 1}') ?? 1,
      total:
          int.tryParse('${metadata['total'] ?? parsedRows.length}') ??
          parsedRows.length,
      metadata: metadata,
    );
  }

  Future<Map<String, dynamic>> create(
    String resource,
    Map<String, dynamic> payload,
  ) async {
    final response = await _client.post(
      Uri.parse('$baseUrl/$resource'),
      headers: _headers,
      body: jsonEncode(payload),
    );
    final body = _decode(response);
    clearCache();
    return body;
  }

  Future<Map<String, dynamic>> update(
    String resource,
    String id,
    Map<String, dynamic> payload,
  ) async {
    final response = await _client.patch(
      Uri.parse('$baseUrl/$resource/$id'),
      headers: _headers,
      body: jsonEncode(payload),
    );
    final body = _decode(response);
    clearCache();
    return body;
  }

  Future<void> delete(String resource, String id) async {
    final response = await _client.delete(
      Uri.parse('$baseUrl/$resource/$id'),
      headers: _headers,
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      _decode(response);
    }
    clearCache();
  }

  void clearCache() {
    _cache.clear();
    _pendingGets.clear();
  }

  void clearSession() {
    token = null;
    readOnly = false;
    clearCache();
  }

  Future<Map<String, dynamic>> _getJson(
    Uri uri, {
    bool forceRefresh = false,
  }) async {
    final key = uri.toString();
    final cached = _cache[key];
    if (!forceRefresh &&
        cached != null &&
        cached.expiresAt.isAfter(DateTime.now())) {
      return Map<String, dynamic>.from(cached.body);
    }
    final pending = _pendingGets[key];
    if (!forceRefresh && pending != null) {
      return Map<String, dynamic>.from(await pending);
    }
    final requestUri = forceRefresh
        ? uri.replace(
            queryParameters: {
              ...uri.queryParameters,
              '_refresh': '${DateTime.now().microsecondsSinceEpoch}',
            },
          )
        : uri;
    final request = _client.get(requestUri, headers: _headers).then(_decode);
    if (!forceRefresh) _pendingGets[key] = request;
    try {
      final body = await request;
      _cache[key] = _CachedApiResponse(
        Map<String, dynamic>.from(body),
        DateTime.now().add(_cacheDuration),
      );
      return Map<String, dynamic>.from(body);
    } finally {
      _pendingGets.remove(key);
    }
  }

  Future<String> downloadReport(
    String report,
    String format, {
    String query = '',
    Map<String, String> filters = const {},
  }) async {
    final uri = Uri.parse('$baseUrl/reports/$report').replace(
      queryParameters: {
        'format': format,
        if (query.trim().isNotEmpty) 'q': query.trim(),
        for (final entry in filters.entries)
          if (entry.value.trim().isNotEmpty) entry.key: entry.value,
      },
    );
    final response = await _client.get(uri, headers: _headers);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      _decode(response);
    }
    final extension = format == 'pdf'
        ? 'pdf'
        : format == 'xlsx'
        ? 'xlsx'
        : 'csv';
    return FileSaver.instance.saveFile(
      name: '${report}_${DateTime.now().toIso8601String().substring(0, 10)}',
      bytes: Uint8List.fromList(response.bodyBytes),
      fileExtension: extension,
      mimeType: format == 'pdf'
          ? MimeType.pdf
          : format == 'xlsx'
          ? MimeType.microsoftExcel
          : MimeType.csv,
    );
  }

  Map<String, dynamic> _decode(http.Response response) {
    final Object? decoded = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body);
    final body = decoded is Map<String, dynamic>
        ? decoded
        : <String, dynamic>{'data': decoded};
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final apiError = body['error'];
      final message = apiError is Map<String, dynamic>
          ? apiError['message']?.toString()
          : null;
      throw ApiException(message ?? 'Request failed', response.statusCode);
    }
    return body;
  }
}
