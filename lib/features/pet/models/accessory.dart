class Accessory {
  const Accessory({
    required this.id,
    required this.name,
    required this.emoji,
    required this.unlockLevel,
  });

  final String id;
  final String name;
  final String emoji;
  final int unlockLevel;
}

const accessoriesCatalog = <Accessory>[
  Accessory(id: 'party_hat', name: 'Party Hat', emoji: '🎩', unlockLevel: 1),
  Accessory(id: 'bow', name: 'Bow', emoji: '🎀', unlockLevel: 2),
  Accessory(id: 'sunglasses', name: 'Sunglasses', emoji: '🕶️', unlockLevel: 3),
  Accessory(id: 'scarf', name: 'Scarf', emoji: '🧣', unlockLevel: 4),
  Accessory(id: 'crown', name: 'Crown', emoji: '👑', unlockLevel: 5),
  Accessory(id: 'bowtie', name: 'Bowtie', emoji: '🎗️', unlockLevel: 6),
];
