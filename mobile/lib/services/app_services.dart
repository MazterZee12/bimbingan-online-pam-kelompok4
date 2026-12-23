import 'package:bimbingan_online/core/network/api_client.dart';
import 'package:bimbingan_online/services/api/announcement_api.dart';
import 'package:bimbingan_online/services/api/assignment_api.dart';
import 'package:bimbingan_online/services/api/auth_api.dart';
import 'package:bimbingan_online/services/api/class_api.dart';
import 'package:bimbingan_online/services/api/dashboard_api.dart';
import 'package:bimbingan_online/services/api/enrollment_api.dart';
import 'package:bimbingan_online/services/api/material_api.dart';
import 'package:bimbingan_online/services/api/notification_api.dart';
import 'package:bimbingan_online/services/api/payment_api.dart';
import 'package:bimbingan_online/services/api/recap_api.dart';
import 'package:bimbingan_online/services/api/session_api.dart';
import 'package:bimbingan_online/services/api/user_api.dart';

/// Wadah semua service API, diambil di layar lewat context.read<AppServices>().
class AppServices {
  AppServices(this.api)
      : auth = AuthApi(api),
        users = UserApi(api),
        classes = ClassApi(api),
        enrollments = EnrollmentApi(api),
        payments = PaymentApi(api),
        materials = MaterialApi(api),
        assignments = AssignmentApi(api),
        announcements = AnnouncementApi(api),
        sessions = SessionApi(api),
        recaps = RecapApi(api),
        dashboard = DashboardApi(api),
        notifications = NotificationApi(api);

  final ApiClient api;
  final AuthApi auth;
  final UserApi users;
  final ClassApi classes;
  final EnrollmentApi enrollments;
  final PaymentApi payments;
  final MaterialApi materials;
  final AssignmentApi assignments;
  final AnnouncementApi announcements;
  final SessionApi sessions;
  final RecapApi recaps;
  final DashboardApi dashboard;
  final NotificationApi notifications;
}
