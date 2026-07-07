class SnakeReference {
  final String commonName;
  final String scientificName;
  final String imageAsset;
  final String keyMarkers;

  const SnakeReference({
    required this.commonName,
    required this.scientificName,
    required this.imageAsset,
    required this.keyMarkers,
  });
}

/// Reference set for medically significant venomous species.
/// Replace placeholder images with properly licensed/sourced photos.
const List<SnakeReference> snakeReferences = [
  SnakeReference(
    commonName: 'Philippine Cobra',
    scientificName: 'Naja philippinensis',
    imageAsset: 'assets/images/snakes/naja_philippinensis.png',
    keyMarkers: 'Hood when threatened, can spit venom, found in lowlands.',
  ),
  SnakeReference(
    commonName: 'Samar Cobra',
    scientificName: 'Naja samarensis',
    imageAsset: 'assets/images/snakes/naja_samarensis.png',
    keyMarkers:
        'Smaller hood than N. philippinensis, found in Visayas/Mindanao.',
  ),
  // Add remaining 3-4 species for the pilot region.
];
