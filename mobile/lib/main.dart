import 'package:bimbingan_online/app.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    runApp(SetupErrorApp(message: '$e'));
    return;
  }
  FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);
  final prefs = await SharedPreferences.getInstance();
  runApp(BimbinganApp(prefs: prefs));
}
