import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../services/location_service.dart';
import '../services/sms_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'hospital_map_screen.dart';

/// Runs the emergency chain: GPS capture, alert attempt, then hospital routing.
class SosFlowScreen extends StatefulWidget {
  const SosFlowScreen({super.key});

  @override
  State<SosFlowScreen> createState() => _SosFlowScreenState();
}

class _SosFlowScreenState extends State<SosFlowScreen> {
  String _status = 'Capturing location...';
  int _step = 0;

  @override
  void initState() {
    super.initState();
    _runEmergencyChain();
  }

  Future<void> _runEmergencyChain() async {
    final position = await LocationService.getCurrentLocation();
    LatLng? emergencyLocation;

    if (position == null) {
      setState(() {
        _step = 2;
        _status =
            'Location unavailable. Opening nearest hospitals immediately.';
      });
    } else {
      emergencyLocation = LatLng(position.latitude, position.longitude);
      final incident = await StorageService.logIncident(
        position.latitude,
        position.longitude,
      );
      setState(() {
        _step = 1;
        _status = 'Location captured. Preparing SMS alert...';
      });

      await SmsService.sendAlertForIncident(incident);
      setState(() {
        _step = 2;
        _status = 'Alert handled. Opening nearest hospitals...';
      });
    }

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HospitalMapScreen(
            autoRouteNearest: true,
            initialUserLocation: emergencyLocation,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ink,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton.filledTonal(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                  tooltip: 'Cancel',
                ),
              ),
              const Spacer(),
              Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.emergency.withValues(alpha: 0.18),
                ),
                child: const Center(
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 5,
                  ),
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'Emergency flow active',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                _status,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                  height: 1.35,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 26),
              _ProgressRail(activeStep: _step),
              const Spacer(),
              FilledButton.tonalIcon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HospitalMapScreen()),
                ),
                icon: const Icon(Icons.local_hospital),
                label: const Text('Hospital Map'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressRail extends StatelessWidget {
  final int activeStep;

  const _ProgressRail({required this.activeStep});

  @override
  Widget build(BuildContext context) {
    final steps = [
      (Icons.my_location, 'GPS'),
      (Icons.sms, 'SMS'),
      (Icons.local_hospital, 'Hospital'),
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          _StepDot(
            icon: steps[i].$1,
            label: steps[i].$2,
            active: i <= activeStep,
          ),
          if (i != steps.length - 1)
            Container(
              width: 36,
              height: 2,
              margin: const EdgeInsets.only(bottom: 22),
              color: i < activeStep ? AppColors.care : Colors.white24,
            ),
        ],
      ],
    );
  }
}

class _StepDot extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;

  const _StepDot({
    required this.icon,
    required this.label,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.care : Colors.white24;
    return Column(
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: color,
          child: Icon(icon, color: Colors.white, size: 22),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: active ? Colors.white : Colors.white54,
            fontWeight: FontWeight.w800,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
