import 'package:flutter/foundation.dart';

/// Penanda tab aktif pada bottom navigation, agar halaman dalam tab bisa berpindah tab.
class ShellTabs extends ChangeNotifier {
  int index = 0;

  void go(int i) {
    if (i == index) return;
    index = i;
    notifyListeners();
  }
}
