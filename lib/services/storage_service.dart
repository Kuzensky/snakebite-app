import 'package:hive_flutter/hive_flutter.dart';
import '../models/contact.dart';
import '../models/incident.dart';

/// All data here is local-first: nothing in this service ever requires
/// a network connection to read or write.
class StorageService {
  static const String contactsBox = 'contacts';
  static const String incidentsBox = 'incidents';

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(EmergencyContactAdapter());
    Hive.registerAdapter(IncidentAdapter());
    await Hive.openBox<EmergencyContact>(contactsBox);
    await Hive.openBox<Incident>(incidentsBox);
  }

  static Box<EmergencyContact> get contacts =>
      Hive.box<EmergencyContact>(contactsBox);

  static Box<Incident> get incidents => Hive.box<Incident>(incidentsBox);

  static Future<void> addContact(EmergencyContact contact) async {
    await contacts.add(contact);
  }

  static List<EmergencyContact> getContacts() => contacts.values.toList();

  static Future<Incident> logIncident(double lat, double lng) async {
    final incident = Incident(
      latitude: lat,
      longitude: lng,
      timestamp: DateTime.now(),
    );
    await incidents.add(incident);
    return incident;
  }

  static Future<void> markIncidentSent(Incident incident) async {
    incident.smsSent = true;
    await incident.save(); // Hive persists in place, still fully offline
  }

  /// Any incidents whose SMS never went out — used to retry sending
  /// once a signal is detected.
  static List<Incident> getUnsentIncidents() =>
      incidents.values.where((i) => !i.smsSent).toList();
}
