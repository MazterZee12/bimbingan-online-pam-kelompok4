import 'package:flutter/material.dart';

/// Kunci global untuk navigasi dari luar widget (misalnya saat notifikasi diketuk).
class AppNavigator {
  static final GlobalKey<NavigatorState> key = GlobalKey<NavigatorState>();
  static final GlobalKey<ScaffoldMessengerState> messenger = GlobalKey<ScaffoldMessengerState>();
}
