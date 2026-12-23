import 'package:bimbingan_online/models/session_model.dart';
import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/calendar/v3.dart' as gcal;

class CalendarException implements Exception {
  const CalendarException(this.message);
  final String message;

  @override
  String toString() => message;
}

class CalendarResult {
  const CalendarResult({required this.eventId, this.meetLink});
  final String eventId;
  final String? meetLink;
}

/// F14: membuat event Google Calendar beserta tautan Google Meet memakai akun Google tutor.
class CalendarService {
  CalendarService() : _google = GoogleSignIn(scopes: const ['email', 'https://www.googleapis.com/auth/calendar.events']);

  final GoogleSignIn _google;

  Future<gcal.CalendarApi> _api() async {
    final account = await _google.signInSilently() ?? await _google.signIn();
    if (account == null) throw const CalendarException('Masuk dengan Google dibatalkan.');
    final client = await _google.authenticatedClient();
    if (client == null) throw const CalendarException('Izin Google Calendar belum diberikan.');
    return gcal.CalendarApi(client);
  }

  Future<CalendarResult> createEvent({
    required String title,
    String? description,
    required DateTime start,
    required DateTime end,
    List<String> attendeeEmails = const [],
  }) async {
    try {
      final api = await _api();
      final event = gcal.Event(
        summary: title,
        description: description,
        start: gcal.EventDateTime(dateTime: start.toUtc(), timeZone: 'UTC'),
        end: gcal.EventDateTime(dateTime: end.toUtc(), timeZone: 'UTC'),
        attendees: attendeeEmails.map((e) => gcal.EventAttendee(email: e)).toList(),
        conferenceData: gcal.ConferenceData(
          createRequest: gcal.CreateConferenceRequest(
            requestId: DateTime.now().microsecondsSinceEpoch.toString(),
            conferenceSolutionKey: gcal.ConferenceSolutionKey(type: 'hangoutsMeet'),
          ),
        ),
      );
      final created = await api.events.insert(event, 'primary', conferenceDataVersion: 1, sendUpdates: 'all');
      return CalendarResult(eventId: created.id ?? '', meetLink: created.hangoutLink ?? _videoEntry(created));
    } on CalendarException {
      rethrow;
    } catch (e) {
      throw CalendarException('Gagal membuat event Google Calendar. $e');
    }
  }

  Future<void> updateEvent(String eventId, {required String title, String? description, required DateTime start, required DateTime end}) async {
    try {
      final api = await _api();
      final patch = gcal.Event(
        summary: title,
        description: description,
        start: gcal.EventDateTime(dateTime: start.toUtc(), timeZone: 'UTC'),
        end: gcal.EventDateTime(dateTime: end.toUtc(), timeZone: 'UTC'),
      );
      await api.events.patch(patch, 'primary', eventId, sendUpdates: 'all');
    } on CalendarException {
      rethrow;
    } catch (e) {
      throw CalendarException('Gagal memperbarui event Google Calendar. $e');
    }
  }

  Future<void> deleteEvent(String eventId) async {
    try {
      final api = await _api();
      await api.events.delete('primary', eventId, sendUpdates: 'all');
    } on CalendarException {
      rethrow;
    } catch (e) {
      throw CalendarException('Gagal menghapus event Google Calendar. $e');
    }
  }

  String? _videoEntry(gcal.Event event) {
    final entries = event.conferenceData?.entryPoints;
    if (entries == null) return null;
    for (final entry in entries) {
      if (entry.entryPointType == 'video' && entry.uri != null) return entry.uri;
    }
    return null;
  }

  /// Tautan "tambahkan ke Google Calendar" untuk siswa, tanpa perlu izin OAuth.
  static Uri addToCalendarUri(SessionModel session) {
    String stamp(DateTime d) {
      final u = d.toUtc();
      String two(int n) => n.toString().padLeft(2, '0');
      return '${u.year}${two(u.month)}${two(u.day)}T${two(u.hour)}${two(u.minute)}${two(u.second)}Z';
    }

    return Uri.https('calendar.google.com', '/calendar/render', {
      'action': 'TEMPLATE',
      'text': session.title,
      'dates': '${stamp(session.startsAt)}/${stamp(session.endsAt)}',
      'details': session.description ?? '',
      'location': session.meetLink ?? '',
    });
  }
}
