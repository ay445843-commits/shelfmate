import 'dart:async';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._auth, this._storage) {
    _sub = _auth.userChanges.listen((u) {
      user = u;
      ready = true;
      notifyListeners();
    });
  }
  final AuthService _auth;
  final StorageService _storage;
  late final StreamSubscription<User?> _sub;

  User? user;
  bool ready = false;
  bool busy = false;
  String? error;

  Future<bool> signIn(String email, String pass) =>
      _run(() => _auth.signIn(email, pass));

  Future<bool> register(String name, String email, String pass) =>
      _run(() => _auth.register(name, email, pass));

  Future<void> signOut() => _auth.signOut();

  Future<bool> updateAvatar(File file) => _run(() async {
        final url = await _storage.uploadAvatar(user!.uid, file);
        await user!.updatePhotoURL(url);
        await user!.reload();
      });

  Future<bool> _run(Future<void> Function() action) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on FirebaseAuthException catch (e) {
      error = switch (e.code) {
        'invalid-email' => 'Invalid email address.',
        'user-not-found' || 'wrong-password' || 'invalid-credential' =>
          'Wrong email or password.',
        'email-already-in-use' => 'This email is already registered.',
        'weak-password' => 'Password must be at least 6 characters.',
        'network-request-failed' => 'No internet connection.',
        _ => e.message ?? 'Authentication failed.',
      };
      return false;
    } on FirebaseException catch (e) {
      error = e.message ?? 'Upload failed.';
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
