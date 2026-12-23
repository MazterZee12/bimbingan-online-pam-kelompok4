import 'package:bimbingan_online/core/routing/app_navigator.dart';
import 'package:bimbingan_online/core/utils/json_utils.dart';
import 'package:bimbingan_online/features/notifications/notifications_screen.dart';
import 'package:bimbingan_online/screens/admin/payment_detail_screen.dart';
import 'package:bimbingan_online/screens/shared/announcements_screen.dart';
import 'package:bimbingan_online/screens/shared/assignment_detail_screen.dart';
import 'package:bimbingan_online/screens/shared/class_detail_screen.dart';
import 'package:bimbingan_online/screens/shared/schedule_screen.dart';
import 'package:bimbingan_online/screens/shared/submissions_screen.dart';
import 'package:bimbingan_online/screens/student/my_enrollments_screen.dart';
import 'package:flutter/material.dart';

/// Membuka halaman terkait saat notifikasi diketuk. Isi data berasal dari backend (lihat docs/API_CONTRACT.md).
class NotificationRouter {
  static void open(Map<String, dynamic> data) {
    final nav = AppNavigator.key.currentState;
    if (nav == null) return;

    final classId = Json.intOf(data['class_id']);
    final assignmentId = Json.intOf(data['assignment_id']);
    final paymentId = Json.intOf(data['payment_id']);
    final announcementId = Json.intOf(data['announcement_id']);

    Widget? page;
    switch (Json.str(data['type'])) {
      case 'announcement':
        if (announcementId != null) page = AnnouncementDetailScreen(announcementId: announcementId);
      case 'assignment':
      case 'deadline':
      case 'grade':
        if (assignmentId != null) page = AssignmentDetailScreen(assignmentId: assignmentId);
      case 'submission':
        if (assignmentId != null) page = SubmissionsScreen(assignmentId: assignmentId);
      case 'material':
        if (classId != null) page = ClassDetailScreen(classId: classId);
      case 'session':
        page = const ScheduleScreen();
      case 'payment':
        if (paymentId != null) page = PaymentDetailScreen(paymentId: paymentId);
      case 'payment_result':
        page = const MyEnrollmentsScreen();
    }

    nav.push(MaterialPageRoute<void>(builder: (_) => page ?? const NotificationsScreen()));
  }
}
