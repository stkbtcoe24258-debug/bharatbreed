class BreedInfo {
  final String name;
  final String description;
  final String characteristics;
  final String origin;

  BreedInfo({
    required this.name,
    required this.description,
    required this.characteristics,
    required this.origin,
  });
}

class BreedDatabase {
  static Map<String, BreedInfo> breeds = {
    'MURRAH': BreedInfo(
      name: 'Murrah Buffalo',
      description: 'Premier dairy breed of India',
      characteristics: 'Jet black color, tightly curved horns',
      origin: 'Haryana, India',
    ),
    // Add other breeds from breed_database.py
  };

  static BreedInfo? getBreedInfo(String breedName) {
    return breeds[breedName];
  }
}