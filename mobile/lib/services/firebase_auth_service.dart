import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Pembungkus Firebase Authentication (email dan password, serta Google Sign In).
class FirebaseAuthService {
  FirebaseAuthService() : _google = GoogleSignIn(scopes: const ['email']);

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _google;

  User? get currentUser => _auth.currentUser;

  Future<void> signInWithEmail(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
  }

  Future<void> register(String name, String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
    await cred.user?.updateDisplayName(name.trim());
  }

  /// Mengembalikan false bila pengguna membatalkan pemilihan akun Google.
  Future<bool> signInWithGoogle() async {
    final account = await _google.signIn();
    if (account == null) return false;
    final auth = await account.authentication;
    final credential = GoogleAuthProvider.credential(accessToken: auth.accessToken, idToken: auth.idToken);
    await _auth.signInWithCredential(credential);
    return true;
  }

  Future<String?> idToken({bool refresh = false}) async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return user.getIdToken(refresh);
  }

  Future<void> signOut() async {
    try {
      await _google.signOut();
    } catch (_) {
      // belum masuk lewat Google, abaikan
    }
    await _auth.signOut();
  }

  static String messageFor(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi salah.';
      case 'user-disabled':
        return 'Akun ini dinonaktifkan.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan masuk.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah, minimal 6 karakter.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi beberapa saat.';
      case 'network-request-failed':
        return 'Tidak dapat terhubung ke internet.';
      default:
        return e.message ?? 'Autentikasi gagal. Coba lagi.';
    }
  }
}
