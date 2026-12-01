import 'package:flutter/foundation.dart';

import '../data/app_exception.dart';
import '../data/models/profile.dart';
import '../data/repositories/auth_repository.dart';

class AuthController extends ChangeNotifier {
  AuthController(this._repo);

  final AuthRepository _repo;
  bool busy = false;
  String? error;

  Profile? get user => _repo.currentUser;

  Future<bool> signIn(String email, String password) =>
      _run(() => _repo.signIn(email, password));

  Future<bool> register(String name, String email, String password) =>
      _run(() => _repo.register(name, email, password));

  Future<void> signOut() async {
    await _repo.signOut();
    notifyListeners();
  }

  void clearError() => error = null;

  Future<bool> _run(Future<Object> Function() action) async {
    if (busy) return false;
    busy = true;
    error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on AppException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Terjadi gangguan. Coba lagi.';
    } finally {
      busy = false;
      notifyListeners();
    }
    return false;
  }
}
