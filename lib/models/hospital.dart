class Hospital {
  final String name;
  final double latitude;
  final double longitude;
  final bool hasAntivenom;
  final String contactNumber;

  const Hospital({
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.hasAntivenom,
    required this.contactNumber,
  });
}
