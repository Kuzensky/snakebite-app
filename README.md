# Snakebite SOS — MVP (Android, Offline-First)

Flutter implementation of the hackathon MVP scope: one-touch SOS, offline GPS,
queued SMS alerts, offline first-aid guide, offline hospital locator, snake ID
reference. Android only (see project notes on why iOS SMS isn't viable for
this flow).

## Project Structure

```
snakebite_app/
├── pubspec.yaml                  # dependencies (Hive, geolocator, telephony, flutter_map)
├── android_manifest_snippet/
│   └── PERMISSIONS_TO_ADD.xml    # merge into android/app/src/main/AndroidManifest.xml
├── assets/
│   ├── images/firstaid/          # first-aid icon images (add your own)
│   ├── images/snakes/            # snake reference photos (add your own)
│   ├── maps/pilot_province/      # offline MBTiles/OSM tiles for the pilot region
│   └── data/                     # any extra bundled JSON/data files
└── lib/
    ├── main.dart                 # entry point, initializes local storage
    ├── models/
    │   ├── contact.dart          # Hive model: emergency contacts
    │   ├── incident.dart         # Hive model: logged SOS incidents
    │   └── hospital.dart         # plain model: hospital locations
    ├── services/
    │   ├── storage_service.dart  # Hive read/write, fully offline
    │   ├── location_service.dart # GPS capture, device-only, no network
    │   └── sms_service.dart      # native SMS send + retry-queue logic
    ├── data/
    │   ├── hospitals.dart        # hardcoded pilot-province hospital list
    │   ├── first_aid_content.dart# first-aid steps (Tagalog + English)
    │   └── snakes_content.dart   # snake ID reference entries
    └── screens/
        ├── home_screen.dart          # the single big SOS button
        ├── sos_flow_screen.dart      # runs the full emergency chain
        ├── first_aid_screen.dart     # swipeable visual instructions
        ├── hospital_map_screen.dart  # offline map with hospital pins
        ├── snake_id_screen.dart      # snake reference gallery
        └── contacts_setup_screen.dart# add/view emergency contacts
```

## Setup

1. Install Flutter SDK, then from the project root:
   ```
   flutter pub get
   flutter packages pub run build_runner build
   ```
   (build_runner generates the Hive `.g.dart` adapter files for
   `contact.dart` and `incident.dart` — required before first run.)

2. Add the permissions from `android_manifest_snippet/PERMISSIONS_TO_ADD.xml`
   into `android/app/src/main/AndroidManifest.xml`.

3. Drop real assets into `assets/images/firstaid/`, `assets/images/snakes/`,
   and `assets/maps/pilot_province/` (matching the filenames referenced in
   `lib/data/`).

4. Replace the placeholder hospital coordinates in `lib/data/hospitals.dart`
   with real pilot-province data.

5. Run on a physical Android device (required for real SMS/GPS testing —
   the emulator can fake GPS but not real SMS delivery):
   ```
   flutter run
   ```

## What's Stubbed vs Real

- **Real and functional:** GPS capture, local Hive storage, SMS sending via
  native Android SmsManager, the full one-touch navigation chain.
- **Stubbed, needs your input:** hospital dataset (placeholder coords),
  first-aid images (placeholder paths), snake photos (placeholder paths),
  offline map tiles (currently points at a live OSM tile URL for dev
  convenience — swap for bundled MBTiles before the offline demo).

## Before Demo Day

- Swap the `TileLayer` `urlTemplate` in `hospital_map_screen.dart` for a
  local/bundled tile source so the map works in airplane mode.
- Test the full flow in airplane mode, on a real phone, multiple times.
- Pre-register at least one real test contact phone number via the
  Emergency Contacts screen before testing SMS.
