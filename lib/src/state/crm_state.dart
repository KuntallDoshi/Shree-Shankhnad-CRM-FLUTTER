import 'package:flutter/foundation.dart';

import '../api_client.dart';

class CrmState extends ChangeNotifier {
  CrmState({ApiClient? api}) : api = api ?? ApiClient();

  final ApiClient api;
  Map<String, dynamic>? _user;

  Map<String, dynamic>? get user => _user;
  bool get isSignedIn => _user != null;

  void completeLogin(Map<String, dynamic> user) {
    _user = Map<String, dynamic>.unmodifiable(user);
    notifyListeners();
  }

  void logout() {
    api.clearSession();
    _user = null;
    notifyListeners();
  }
}
