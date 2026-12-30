import 'dart:async';

import 'package:flutter/foundation.dart';

import '../api_client.dart';
import 'session_storage.dart';

const _tokenStorageKey = 'shree_shankhnad_auth_token';

class CrmState extends ChangeNotifier {
  CrmState({
    ApiClient? api,
    String? Function(String key)? readToken,
    void Function(String key, String token)? writeToken,
    void Function(String key)? clearToken,
  }) : api = api ?? ApiClient(),
       _readToken = readToken ?? readStoredToken,
       _writeToken = writeToken ?? writeStoredToken,
       _clearToken = clearToken ?? clearStoredToken {
    this.api.onUnauthorized = logout;
    final savedToken = _readToken(_tokenStorageKey)?.trim();
    if (savedToken != null && savedToken.isNotEmpty) {
      _restoring = true;
      unawaited(_restoreSession(savedToken));
    }
  }

  final ApiClient api;
  final String? Function(String key) _readToken;
  final void Function(String key, String token) _writeToken;
  final void Function(String key) _clearToken;

  Map<String, dynamic>? _user;
  bool _restoring = false;
  String? _restoreError;
  int _sessionGeneration = 0;

  Map<String, dynamic>? get user => _user;
  bool get isSignedIn => _user != null;
  bool get restoring => _restoring;
  String? get restoreError => _restoreError;

  void completeLogin(Map<String, dynamic> user) {
    _sessionGeneration += 1;
    final activeToken = api.token?.trim();
    if (activeToken != null && activeToken.isNotEmpty) {
      _writeToken(_tokenStorageKey, activeToken);
    }
    _restoreError = null;
    _restoring = false;
    _user = Map<String, dynamic>.unmodifiable(user);
    notifyListeners();
  }

  Future<void> retryRestore() async {
    final savedToken = _readToken(_tokenStorageKey)?.trim();
    if (savedToken == null || savedToken.isEmpty) {
      logout();
      return;
    }
    _restoreError = null;
    _restoring = true;
    notifyListeners();
    await _restoreSession(savedToken);
  }

  Future<void> _restoreSession(String savedToken) async {
    final generation = ++_sessionGeneration;
    try {
      final restoredUser = await api.restoreSession(savedToken);
      if (generation != _sessionGeneration) return;
      _user = Map<String, dynamic>.unmodifiable({
        ...restoredUser,
        'readOnly': api.readOnly,
      });
      _restoreError = null;
      _restoring = false;
      notifyListeners();
    } on ApiException catch (error) {
      if (generation != _sessionGeneration) return;
      if (error.statusCode == 401) {
        logout();
        return;
      }
      _restoreError = error.message;
      _restoring = false;
      notifyListeners();
    } catch (_) {
      if (generation != _sessionGeneration) return;
      _restoreError =
          'Could not verify your saved session. Check your connection and retry.';
      _restoring = false;
      notifyListeners();
    }
  }

  void logout() {
    _sessionGeneration += 1;
    _clearToken(_tokenStorageKey);
    api.clearSession();
    _user = null;
    _restoreError = null;
    _restoring = false;
    notifyListeners();
  }
}
