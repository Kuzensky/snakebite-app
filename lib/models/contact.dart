import 'package:hive/hive.dart';

part 'contact.g.dart';

@HiveType(typeId: 0)
class EmergencyContact extends HiveObject {
  @HiveField(0)
  String name;

  @HiveField(1)
  String phoneNumber;

  @HiveField(2)
  String relationship; // e.g. "Family", "Barangay Health Worker"

  EmergencyContact({
    required this.name,
    required this.phoneNumber,
    required this.relationship,
  });
}
