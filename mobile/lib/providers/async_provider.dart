import 'package:bimbingan_online/core/network/api_exception.dart';
import 'package:flutter/foundation.dart';

/// Penyimpan status muat data (memuat, data, error) untuk satu layar atau satu bagian layar.
class AsyncProvider<T> extends ChangeNotifier {
  AsyncProvider(this._loader);

  final Future<T> Function() _loader;

  T? data;
  bool loading = false;
  String? error;
  bool _disposed = false;

  Future<void> load({bool silent = false}) async {
    if (!silent) {
      loading = true;
      error = null;
      _notify();
    }
    try {
      data = await _loader();
      error = null;
    } on ApiException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Terjadi kesalahan. Coba lagi.';
    }
    loading = false;
    _notify();
  }

  /// Ubah data lokal tanpa memanggil server (pembaruan optimistis).
  void mutate(T Function(T current) change) {
    final current = data;
    if (current == null) return;
    data = change(current);
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
