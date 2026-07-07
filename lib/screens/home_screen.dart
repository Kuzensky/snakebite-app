import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'contacts_setup_screen.dart';
import 'first_aid_screen.dart';
import 'hospital_map_screen.dart';
import 'profile_screen.dart';
import 'snake_id_screen.dart';
import 'sos_flow_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseScale;
  late final Animation<double> _pulseOpacity;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
    _pulseScale = Tween<double>(begin: 0.92, end: 1.16).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOut),
    );
    _pulseOpacity = Tween<double>(begin: 0.26, end: 0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          children: [
            const _EmergencyHeader(),
            const SizedBox(height: 22),
            Center(
              child: _PulseSosButton(
                scale: _pulseScale,
                opacity: _pulseOpacity,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SosFlowScreen()),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const _LocationAlertCard(),
            const SizedBox(height: 14),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.06,
              children: [
                _HomeAction(
                  icon: Icons.health_and_safety,
                  label: 'First Aid',
                  subtitle: 'Step-by-step snakebite first aid',
                  color: AppColors.care,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const FirstAidScreen()),
                  ),
                ),
                _HomeAction(
                  icon: Icons.local_hospital,
                  label: 'Hospitals',
                  subtitle: 'Find nearby hospitals',
                  color: AppColors.emergency,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const HospitalMapScreen(),
                    ),
                  ),
                ),
                _HomeAction(
                  icon: Icons.groups_rounded,
                  label: 'Contacts',
                  subtitle: 'Emergency contacts',
                  color: AppColors.warning,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ContactsSetupScreen(),
                    ),
                  ),
                ),
                _HomeAction(
                  icon: Icons.visibility,
                  label: 'Snake ID',
                  subtitle: 'Identify snakes and stay safe',
                  color: AppColors.ink,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SnakeIdScreen()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const _EmergencyTip(),
          ],
        ),
      ),
    );
  }
}

class _EmergencyHeader extends StatelessWidget {
  const _EmergencyHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Snakebite SOS',
                style: TextStyle(
                  color: AppColors.ink,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 7),
              Row(
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: AppColors.emergency.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.verified_user,
                      color: AppColors.emergency,
                      size: 15,
                    ),
                  ),
                  const SizedBox(width: 7),
                  const Text(
                    'Fast help. Save lives.',
                    style: TextStyle(
                      color: AppColors.ink,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        IconButton.outlined(
          tooltip: 'User Profile',
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ProfileScreen()),
          ),
          icon: const Icon(Icons.account_circle_outlined),
        ),
      ],
    );
  }
}

class _PulseSosButton extends StatelessWidget {
  final Animation<double> scale;
  final Animation<double> opacity;
  final VoidCallback onTap;

  const _PulseSosButton({
    required this.scale,
    required this.opacity,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 284,
      height: 284,
      child: AnimatedBuilder(
        animation: scale,
        builder: (context, child) {
          return Stack(
            alignment: Alignment.center,
            children: [
              for (final multiplier in const [1.0, 0.82])
                Transform.scale(
                  scale: scale.value * multiplier,
                  child: Opacity(
                    opacity: opacity.value,
                    child: Container(
                      width: 246,
                      height: 246,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.emergency.withValues(alpha: 0.45),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
              child!,
            ],
          );
        },
        child: Semantics(
          button: true,
          label: 'Start snakebite SOS emergency flow',
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Container(
              width: 218,
              height: 218,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFFF2A22), AppColors.emergencyDark],
                ),
                border: Border.all(color: Colors.white, width: 8),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.emergency.withValues(alpha: 0.28),
                    blurRadius: 30,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.phone_in_talk_rounded,
                      color: Colors.white, size: 34),
                  SizedBox(height: 10),
                  Text(
                    'SOS',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 54,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0,
                      height: 0.95,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'TAP TO ALERT',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LocationAlertCard extends StatelessWidget {
  const _LocationAlertCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.emergency.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.location_on,
                  color: AppColors.emergency, size: 28),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Share your location and get help fast',
                    style: TextStyle(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Your location will be sent to emergency contacts',
                    style: TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                      height: 1.25,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _HomeAction({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, color: color, size: 26),
                  ),
                  const Spacer(),
                  const Icon(Icons.chevron_right, color: AppColors.muted),
                ],
              ),
              const Spacer(),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 12,
                  height: 1.25,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmergencyTip extends StatelessWidget {
  const _EmergencyTip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.emergency.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.emergency.withValues(alpha: 0.10)),
      ),
      child: const Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.emergency,
            foregroundColor: Colors.white,
            child: Icon(Icons.shield, size: 20),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'In an emergency, stay calm and tap SOS',
                  style: TextStyle(
                    color: AppColors.emergencyDark,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Help is on the way.',
                  style: TextStyle(
                    color: AppColors.emergencyDark,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
