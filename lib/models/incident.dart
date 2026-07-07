import 'package:hive/hive.dart';

part 'incident.g.dart';

@HiveType(typeId: 1)
class Incident extends HiveObject {
  @HiveField(0)
  double latitude;

  @HiveField(1)
  double longitude;

  @HiveField(2)
  DateTime timestamp;

  @HiveField(3)
  bool smsSent; // false until queue successfully flushes

  @HiveField(4)
  String? notes;

  Incident({
    required this.latitude,
    required this.longitude,
    required this.timestamp,
    this.smsSent = false,
    this.notes,
  });
}
