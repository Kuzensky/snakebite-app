import 'package:flutter/material.dart';
import '../data/snakes_content.dart';
import '../theme/app_theme.dart';

class SnakeIdScreen extends StatelessWidget {
  const SnakeIdScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Snake Identification')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.camera_alt_outlined, color: AppColors.care),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Use this only as a visual reference. Do not approach or handle the snake.',
                      style: TextStyle(
                        color: AppColors.muted,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          for (final snake in snakeReferences) ...[
            _SnakeCard(snake: snake),
            const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }
}

class _SnakeCard extends StatelessWidget {
  final SnakeReference snake;

  const _SnakeCard({required this.snake});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 16 / 10,
            child: Image.asset(
              snake.imageAsset,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const ColoredBox(
                color: Colors.white,
                child: Icon(Icons.image_not_supported, size: 72),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  snake.commonName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 20,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  snake.scientificName,
                  style: const TextStyle(
                    fontStyle: FontStyle.italic,
                    color: AppColors.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline,
                      size: 20,
                      color: AppColors.care,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        snake.keyMarkers,
                        style: const TextStyle(height: 1.35),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
