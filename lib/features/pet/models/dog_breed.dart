import 'package:flutter/material.dart';

enum DogBreed {
  bulldog,
  airedaleTerrier,
  weimaraner,
}

extension DogBreedX on DogBreed {
  String get key {
    switch (this) {
      case DogBreed.bulldog:
        return 'bulldog';
      case DogBreed.airedaleTerrier:
        return 'airedaleTerrier';
      case DogBreed.weimaraner:
        return 'weimaraner';
    }
  }

  String get displayName {
    switch (this) {
      case DogBreed.bulldog:
        return 'Bulldog';
      case DogBreed.airedaleTerrier:
        return 'Airedale Terrier';
      case DogBreed.weimaraner:
        return 'Weimaraner';
    }
  }

  String get baseEmoji {
    switch (this) {
      case DogBreed.bulldog:
        return '🐶';
      case DogBreed.airedaleTerrier:
        return '🐕';
      case DogBreed.weimaraner:
        return '🦮';
    }
  }

  Color get accent {
    switch (this) {
      case DogBreed.bulldog:
        return const Color(0xFFe17055);
      case DogBreed.airedaleTerrier:
        return const Color(0xFF74b9ff);
      case DogBreed.weimaraner:
        return const Color(0xFFa29bfe);
    }
  }

  static DogBreed fromKey(String? raw) {
    switch (raw) {
      case 'airedaleTerrier':
        return DogBreed.airedaleTerrier;
      case 'weimaraner':
        return DogBreed.weimaraner;
      case 'bulldog':
      default:
        return DogBreed.bulldog;
    }
  }
}
