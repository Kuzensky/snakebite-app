import '../models/hospital.dart';

/// Pilot-province hospital dataset, hardcoded for the MVP.
/// Replace coordinates/names with real, verified data before any
/// real-world pilot — these are placeholders to wire up the map screen.
const List<Hospital> pilotHospitals = [
  Hospital(
    name: 'Provincial Hospital (Pilot Site 1)',
    latitude: 13.7565,
    longitude: 121.0583,
    hasAntivenom: true,
    contactNumber: '0900-000-0001',
  ),
  Hospital(
    name: 'District Hospital (Pilot Site 2)',
    latitude: 13.8000,
    longitude: 121.1000,
    hasAntivenom: true,
    contactNumber: '0900-000-0002',
  ),
  Hospital(
    name: 'Municipal Health Center (Pilot Site 3)',
    latitude: 13.7200,
    longitude: 121.0200,
    hasAntivenom: false,
    contactNumber: '0900-000-0003',
  ),
  // Add up to 5-10 total for the pilot province dataset.
];
