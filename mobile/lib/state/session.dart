import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/api_client.dart';
import '../core/app_config.dart';
import '../data/hrms_repository.dart';
import '../models/app_user.dart';
import '../models/employee.dart';

enum SessionStatus { restoring, signedOut, signedIn }

/// Holds the authenticated user, the Sanctum token and the API address.
///
/// This is the mobile counterpart of the Pinia `stores/auth.ts` store on the
/// web client, with `flutter_secure_storage` standing in for `localStorage`.
class Session extends ChangeNotifier {
  Session({required this.repository, FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const _tokenKey = 'hrms_auth_token';
  static const _baseUrlKey = 'hrms_api_base_url';

  final HrmsRepository repository;
  final FlutterSecureStorage _storage;

  SessionStatus _status = SessionStatus.restoring;
  AppUser? _user;
  Employee? _linkedEmployee;
  bool _demoMode = false;
  String _baseUrl = AppConfig.defaultApiBaseUrl;

  SessionStatus get status => _status;
  AppUser? get user => _user;
  Employee? get linkedEmployee => _linkedEmployee;
  bool get demoMode => _demoMode;
  String get baseUrl => _baseUrl;
  bool get isSignedIn => _status == SessionStatus.signedIn;

  /// True when the signed-in account has an HR/company role and may act on
  /// other people's records (approve leave, run payroll, manage employees).
  bool get canManage {
    if (_demoMode) return true;
    final type = _user?.type?.toLowerCase();
    if (type == null) return true;
    return type != 'employee';
  }

  /// Restores a persisted session on app start.
  Future<void> bootstrap() async {
    _baseUrl = await _read(_baseUrlKey) ?? AppConfig.defaultApiBaseUrl;
    AppConfig.apiBaseUrl = _baseUrl;

    final token = await _read(_tokenKey);
    if (token == null || token.isEmpty) {
      _setStatus(SessionStatus.signedOut);
      return;
    }

    repository.api.token = token;
    try {
      _user = await repository.me();
      _setStatus(SessionStatus.signedIn);
      _resolveLinkedEmployee();
    } on ApiException catch (error) {
      // A network hiccup should not wipe a valid token; only an auth failure.
      if (error.isUnauthorized) {
        await _clearToken();
      } else {
        repository.api.token = token;
      }
      _setStatus(SessionStatus.signedOut);
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    final session = await repository.login(email: email, password: password);
    repository.api.token = session.token;
    repository.demoMode = false;
    _demoMode = false;
    _user = session.user;
    await _write(_tokenKey, session.token);
    _setStatus(SessionStatus.signedIn);
    _resolveLinkedEmployee();
  }

  /// Opens the app with local sample data so the UI can be reviewed without a
  /// reachable Laravel server.
  void startDemoSession() {
    repository.demoMode = true;
    repository.resetDemoState();
    _demoMode = true;
    _user = const AppUser(
      id: 1,
      name: 'Admin User',
      email: 'admin@hrms.com',
      type: 'company',
    );
    _linkedEmployee = const Employee(
      id: 1,
      name: 'John Doe',
      email: 'john.doe@hrms.com',
      employeeCode: 'EMP-1001',
      department: 'Engineering',
      designation: 'Senior Backend Engineer',
    );
    _setStatus(SessionStatus.signedIn);
  }

  Future<void> signOut() async {
    try {
      await repository.logout();
    } on ApiException {
      // Signing out locally is more important than the server round trip.
    }
    await _clearToken();
    repository.demoMode = false;
    repository.resetDemoState();
    _demoMode = false;
    _user = null;
    _linkedEmployee = null;
    _setStatus(SessionStatus.signedOut);
  }

  Future<void> updateBaseUrl(String value) async {
    final trimmed = value.trim().replaceAll(RegExp(r'/+$'), '');
    if (trimmed.isEmpty) return;
    _baseUrl = trimmed;
    AppConfig.apiBaseUrl = trimmed;
    await _write(_baseUrlKey, trimmed);
    notifyListeners();
  }

  /// Links the signed-in user to an employee row so `employee_id`-bound
  /// endpoints (clock-in, leave apply) can be called.
  Future<void> _resolveLinkedEmployee() async {
    final user = _user;
    if (user == null || _demoMode) return;
    try {
      final employee = await repository.employeeForUser(user);
      if (employee != null) {
        _linkedEmployee = employee;
        notifyListeners();
      }
    } on ApiException {
      // Non-fatal: screens that need it prompt the user to pick a record.
    }
  }

  void setLinkedEmployee(Employee employee) {
    _linkedEmployee = employee;
    notifyListeners();
  }

  Future<void> _clearToken() async {
    repository.api.token = null;
    await _delete(_tokenKey);
  }

  void _setStatus(SessionStatus value) {
    _status = value;
    notifyListeners();
  }

  Future<String?> _read(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (_) {
      return null;
    }
  }

  Future<void> _write(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } catch (_) {
      // Secure storage is unavailable on some desktop setups; the in-memory
      // session still works for the current launch.
    }
  }

  Future<void> _delete(String key) async {
    try {
      await _storage.delete(key: key);
    } catch (_) {
      // Ignored for the same reason as _write.
    }
  }
}
