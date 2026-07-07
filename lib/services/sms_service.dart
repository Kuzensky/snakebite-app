import 'package:telephony/telephony.dart';
import '../models/contact.dart';
import '../models/incident.dart';
import 'storage_service.dart';

/// Sends SMS directly via the device radio (2G/3G/4G signal), not data.
/// This works even when there is no mobile data connection, as long as
/// the SIM has basic network/carrier signal.
class SmsService {
  static final Telephony _telephony = Telephony.instance;

  static Future<bool> requestPermission() async {
    final granted = await _telephony.requestPhoneAndSmsPermissions;
    return granted ?? false;
  }

  /// Sends the alert to every registered contact and marks the incident
  /// as sent. If there's no signal at all, this will fail silently per
  /// message — call [retryQueuedAlerts] later (e.g. on app resume, or
  /// a periodic background check) to flush anything unsent.
  static Future<void> sendAlertForIncident(Incident incident) async {
    final contacts = StorageService.getContacts();
    if (contacts.isEmpty) return;

    final message = _buildMessage(incident);
    bool anySent = false;

    for (final EmergencyContact contact in contacts) {
      try {
        await _telephony.sendSms(to: contact.phoneNumber, message: message);
        anySent = true;
      } catch (_) {
        // No signal right now — incident stays marked unsent and will
        // be retried. This is the "queue" behavior from the proposal.
      }
    }

    if (anySent) {
      await StorageService.markIncidentSent(incident);
    }
  }

  /// Call this periodically (e.g. via a connectivity listener or simple
  /// timer) to flush any incidents that failed to send earlier.
  static Future<void> retryQueuedAlerts() async {
    final unsent = StorageService.getUnsentIncidents();
    for (final incident in unsent) {
      await sendAlertForIncident(incident);
    }
  }

  static String _buildMessage(Incident incident) {
    final mapsLink =
        'https://maps.google.com/?q=${incident.latitude},${incident.longitude}';
    return 'SNAKEBITE EMERGENCY ALERT\n'
        'Location: $mapsLink\n'
        'Time: ${incident.timestamp}\n'
        'Sent automatically via Snakebite SOS app.';
  }
}
