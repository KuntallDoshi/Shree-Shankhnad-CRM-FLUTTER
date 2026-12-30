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
    defaultValue: 'https://api.ssrealestate.world/api',
  );

  final http.Client _client;
  final Map<String, _CachedApiResponse> _cache = {};
  final Map<String, Future<Map<String, dynamic>>> _pendingGets = {};
  static const int _maxCacheEntries = 128;
  static const int _requestTimeoutSeconds = int.fromEnvironment(
    'API_TIMEOUT_SECONDS',
    defaultValue: 30,
  );
  static const Duration _requestTimeout = Duration(
    seconds: _requestTimeoutSeconds,
  );
  int _cacheGeneration = 0;
  String? token;
  bool readOnly = false;
  void Function()? onUnauthorized;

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
    final response = await _withTimeout(
      _client.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: _headers,
        body: jsonEncode({'email': email, 'password': password}),
      ),
    );
    final body = _decode(response);
    token = body['token'] as String?;
    final meta = body['meta'];
    readOnly = meta is Map && meta['readOnly'] == true;
    return body;
  }

  Future<Map<String, dynamic>> restoreSession(String savedToken) async {
    final trimmed = savedToken.trim();
    if (trimmed.isEmpty) {
      throw const ApiException('Missing session token', 401);
    }
    token = trimmed;
    clearCache();
    final response = await _withTimeout(
      _client.get(Uri.parse('$baseUrl/auth/me'), headers: _headers),
    );
    final body = _decode(response);
    final user = body['data'];
    if (user is! Map) {
      throw const ApiException('Invalid session response', 401);
    }
    final meta = body['meta'];
    readOnly = meta is Map && meta['readOnly'] == true;
    return Map<String, dynamic>.from(user);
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
    final response = await _withTimeout(
      _client.post(
        Uri.parse('$baseUrl/$resource'),
        headers: _headers,
        body: jsonEncode(payload),
      ),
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
    final response = await _withTimeout(
      _client.patch(
        Uri.parse('$baseUrl/$resource/$id'),
        headers: _headers,
        body: jsonEncode(payload),
      ),
    );
    final body = _decode(response);
    clearCache();
    return body;
  }

  Future<void> delete(String resource, String id) async {
    final response = await _withTimeout(
      _client.delete(Uri.parse('$baseUrl/$resource/$id'), headers: _headers),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      _decode(response);
    }
    clearCache();
  }

  void clearCache() {
    _cacheGeneration += 1;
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
      _cache.remove(key);
      _cache[key] = cached;
      return Map<String, dynamic>.from(cached.body);
    }
    if (cached != null) _cache.remove(key);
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
    final generation = _cacheGeneration;
    final requestToken = token;
    final request = _withTimeout(
      _client.get(requestUri, headers: _headers),
    ).then(_decode);
    if (!forceRefresh) _pendingGets[key] = request;
    try {
      final body = await request;
      if (generation == _cacheGeneration && requestToken == token) {
        _remember(key, body);
      }
      return Map<String, dynamic>.from(body);
    } finally {
      if (identical(_pendingGets[key], request)) _pendingGets.remove(key);
    }
  }

  Future<T> _withTimeout<T>(Future<T> request) => request.timeout(
    _requestTimeout,
    onTimeout: () => throw const ApiException(
      'The CRM server took too long to respond. Please try again.',
    ),
  );

  void _remember(String key, Map<String, dynamic> body) {
    final now = DateTime.now();
    _cache.removeWhere((_, value) => !value.expiresAt.isAfter(now));
    _cache.remove(key);
    _cache[key] = _CachedApiResponse(
      Map<String, dynamic>.from(body),
      now.add(_cacheDuration),
    );
    while (_cache.length > _maxCacheEntries) {
      _cache.remove(_cache.keys.first);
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
    final response = await _withTimeout(_client.get(uri, headers: _headers));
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

  Future<Uint8List> fetchReceiptPdf(
    String report,
    String recordId, {
    bool inline = false,
  }) async {
    final uri = Uri.parse('$baseUrl/reports/$report/receipt-pdf').replace(
      queryParameters: {
        'id': recordId,
        if (inline) 'disposition': 'inline',
      },
    );
    final response = await _withTimeout(_client.get(uri, headers: _headers));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      _decode(response);
    }
    return Uint8List.fromList(response.bodyBytes);
  }

  Future<String> downloadReceiptPdf(
    String report,
    String recordId, {
    String? filePrefix,
  }) async {
    final bytes = await fetchReceiptPdf(report, recordId);
    final safeId = recordId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    return FileSaver.instance.saveFile(
      name: '${filePrefix ?? report}_$safeId',
      bytes: bytes,
      fileExtension: 'pdf',
      mimeType: MimeType.pdf,
    );
  }

  Future<String> downloadBookingDocument(
    String bookingId, {
    String? fileName,
  }) async {
    final uri = Uri.parse(
      '$baseUrl/bookings/${Uri.encodeComponent(bookingId)}/dastavej-file',
    );
    final response = await _withTimeout(_client.get(uri, headers: _headers));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      _decode(response);
    }
    final requestedName = (fileName ?? '').trim();
    final safeName = (requestedName.isEmpty ? 'Dastavej' : requestedName)
        .split(RegExp(r'[/\\]'))
        .last
        .replaceAll(RegExp(r'[\r\n]'), '_');
    final dot = safeName.lastIndexOf('.');
    final rawExtension = dot > 0 ? safeName.substring(dot + 1) : 'bin';
    final extension = RegExp(r'^[A-Za-z0-9]{1,12}$').hasMatch(rawExtension)
        ? rawExtension.toLowerCase()
        : 'bin';
    final name = dot > 0 ? safeName.substring(0, dot) : safeName;
    return FileSaver.instance.saveFile(
      name: name,
      bytes: Uint8List.fromList(response.bodyBytes),
      fileExtension: extension,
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
      final path = response.request?.url.path ?? '';
      if (response.statusCode == 401 &&
          token != null &&
          !path.endsWith('/auth/login') &&
          !path.endsWith('/auth/change-password') &&
          !path.endsWith('/auth/me')) {
        onUnauthorized?.call();
      }
      final apiError = body['error'];
      final message = apiError is Map<String, dynamic>
          ? apiError['message']?.toString()
          : null;
      throw ApiException(message ?? 'Request failed', response.statusCode);
    }
    return body;
  }
}
