import 'package:flutter/foundation.dart';
import '../services/storage_service.dart';

enum UserMode { none, student, counselor }

class AuthProvider extends ChangeNotifier {
  final StorageService _storageService = StorageService();

  UserMode _userMode = UserMode.none;
  bool _isLoggedIn = false;

  UserMode get userMode => _userMode;
  bool get isLoggedIn => _isLoggedIn;
  bool get isCounselor => _userMode == UserMode.counselor;
  bool get isStudent => _userMode == UserMode.student;

  /// Login as student (guest mode - no PIN required)
  void loginAsStudent() {
    _userMode = UserMode.student;
    _isLoggedIn = true;
    notifyListeners();
  }

  /// Verify PIN and authenticate as counselor
  bool loginAsCounselor(String pin) {
    if (_storageService.verifyPin(pin)) {
      _userMode = UserMode.counselor;
      _isLoggedIn = true;
      notifyListeners();
      return true;
    }
    return false;
  }

  /// Logout
  void logout() {
    _userMode = UserMode.none;
    _isLoggedIn = false;
    notifyListeners();
  }

  /// Change PIN (requires current PIN verification)
  Future<bool> changePin(String currentPin, String newPin) async {
    if (_storageService.verifyPin(currentPin)) {
      await _storageService.setAdminPin(newPin);
      return true;
    }
    return false;
  }
}
