import 'dart:async';

import 'package:bimbingan_online/core/network/api_exception.dart';
import 'package:bimbingan_online/core/routing/app_navigator.dart';
import 'package:bimbingan_online/core/storage/session_store.dart';
import 'package:bimbingan_online/features/notifications/push_service.dart';
import 'package:bimbingan_online/models/user_model.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:bimbingan_online/services/firebase_auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

enum AuthStatus { unknown, unauthenticated, authenticated }

/// F01: sesi pengguna. Masuk lewat Firebase, lalu ID token ditukar ke Laravel untuk mendapat data dan role.
class AuthProvider extends ChangeNotifier {
  AuthProvider({required this.services, required this.store, required this.firebase, required this.push});

  final AppServices services;
  final SessionStore store;
  final FirebaseAuthService firebase;
  final PushService push;

  void Function(UserModel user)? onSessionStarted;
  void Function()? onSessionEnded;

  AuthStatus status = AuthStatus.unknown;
  UserModel? user;
  bool busy = false;
  String? error;
  bool _ending = false;

  /// Dipanggil sekali saat aplikasi dibuka.
  Future<void> bootstrap() async {
    if (firebase.currentUser == null) {
      status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }
    try {
      await _syncWithBackend();
    } on ApiException catch (e) {
      await _recover(isNetwork: e.isNetwork, message: e.message);
    } on FirebaseAuthException catch (e) {
      await _recover(isNetwork: e.code == 'network-request-failed', message: FirebaseAuthService.messageFor(e));
    } catch (_) {
      await _recover(isNetwork: false, message: 'Gagal memuat sesi. Silakan masuk kembali.');
    }
    notifyListeners();
  }

  /// Tanpa internet, tetap masuk memakai data tersimpan agar materi offline bisa dibuka.
  Future<void> _recover({required bool isNetwork, required String message}) async {
    final cached = store.loadUser();
    if (isNetwork && cached != null) {
      user = cached;
      status = AuthStatus.authenticated;
      onSessionStarted?.call(cached);
      return;
    }
    await _endSession();
    error = message;
  }

  Future<bool> signInWithEmail(String email, String password) async {
    return _run(() async {
      await firebase.signInWithEmail(email, password);
      return true;
    });
  }

  Future<bool> register(String name, String email, String password) async {
    return _run(() async {
      await firebase.register(name, email, password);
      return true;
    }, refreshToken: true);
  }

  Future<bool> signInWithGoogle() async => _run(firebase.signInWithGoogle);

  Future<bool> _run(Future<bool> Function() step, {bool refreshToken = false}) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      final proceed = await step();
      if (!proceed) return false;
      await _syncWithBackend(refreshToken: refreshToken);
      return true;
    } on FirebaseAuthException catch (e) {
      error = FirebaseAuthService.messageFor(e);
    } on ApiException catch (e) {
      error = e.message;
      await firebase.signOut();
    } catch (_) {
      error = 'Terjadi kesalahan. Coba lagi.';
    } finally {
      busy = false;
      notifyListeners();
    }
    return false;
  }

  Future<void> _syncWithBackend({bool refreshToken = false}) async {
    final token = await firebase.idToken(refresh: refreshToken);
    if (token == null) {
      throw const ApiException('Sesi tidak ditemukan. Silakan masuk kembali.', statusCode: 401);
    }
    final me = await services.auth.login(token);
    user = me;
    status = AuthStatus.authenticated;
    await store.saveUser(me);
    onSessionStarted?.call(me);
    unawaited(push.start());
  }

  Future<void> updateProfile({required String name, String? phone}) async {
    user = await services.auth.updateMe(name: name, phone: phone);
    await store.saveUser(user!);
    notifyListeners();
  }

  Future<void> signOut() async {
    await _endSession();
    AppNavigator.key.currentState?.popUntil((route) => route.isFirst);
    notifyListeners();
  }

  /// Dipasang ke ApiClient.onUnauthorized: token ditolak backend, keluarkan pengguna.
  void handleUnauthorized() {
    if (status == AuthStatus.authenticated) {
      error = 'Sesi berakhir. Silakan masuk kembali.';
      unawaited(signOut());
    }
  }

  Future<void> _endSession() async {
    if (_ending) return;
    _ending = true;
    try {
      await push.stop();
      await firebase.signOut();
      await store.clear();
      user = null;
      status = AuthStatus.unauthenticated;
      onSessionEnded?.call();
    } finally {
      _ending = false;
    }
  }
}
