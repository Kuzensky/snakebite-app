import 'package:flutter/material.dart';
import '../data/first_aid_content.dart';
import '../theme/app_theme.dart';
import 'hospital_map_screen.dart';

class FirstAidScreen extends StatefulWidget {
  const FirstAidScreen({super.key});

  @override
  State<FirstAidScreen> createState() => _FirstAidScreenState();
}

class _FirstAidScreenState extends State<FirstAidScreen> {
  final PageController _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('First Aid')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: LinearProgressIndicator(
              value: (_index + 1) / firstAidSteps.length,
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
              backgroundColor: Colors.black.withValues(alpha: 0.08),
              color: AppColors.care,
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _controller,
              onPageChanged: (value) => setState(() => _index = value),
              itemCount: firstAidSteps.length,
              itemBuilder: (context, index) {
                final step = firstAidSteps[index];
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Step ${index + 1} of ${firstAidSteps.length}',
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: Image.asset(
                            step.imageAsset,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const ColoredBox(
                              color: Colors.white,
                              child: Icon(Icons.image_not_supported, size: 80),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        step.labelTagalog,
                        style: const TextStyle(
                          fontSize: 25,
                          height: 1.15,
                          fontWeight: FontWeight.w900,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        step.labelEnglish,
                        style: const TextStyle(
                          fontSize: 17,
                          height: 1.35,
                          color: AppColors.muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Row(
              children: [
                IconButton.filledTonal(
                  tooltip: 'Previous step',
                  onPressed: _index == 0
                      ? null
                      : () => _controller.previousPage(
                            duration: const Duration(milliseconds: 240),
                            curve: Curves.easeOut,
                          ),
                  icon: const Icon(Icons.chevron_left),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _index == firstAidSteps.length - 1
                        ? () => Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const HospitalMapScreen(),
                              ),
                            )
                        : () => _controller.nextPage(
                              duration: const Duration(milliseconds: 240),
                              curve: Curves.easeOut,
                            ),
                    icon: Icon(_index == firstAidSteps.length - 1
                        ? Icons.local_hospital
                        : Icons.chevron_right),
                    label: Text(_index == firstAidSteps.length - 1
                        ? 'Nearest Hospital'
                        : 'Next Step'),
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
