class Trick {
  const Trick({
    required this.id,
    required this.name,
    required this.requiredLevel,
    required this.requiredPractices,
    required this.energyCost,
  });

  final String id;
  final String name;
  final int requiredLevel;
  final int requiredPractices;
  final int energyCost;
}

const tricksCatalog = <Trick>[
  Trick(id: 'sit', name: 'Sit', requiredLevel: 1, requiredPractices: 5, energyCost: 10),
  Trick(id: 'give_paw', name: 'Give Paw', requiredLevel: 2, requiredPractices: 8, energyCost: 10),
  Trick(id: 'roll_over', name: 'Roll Over', requiredLevel: 3, requiredPractices: 12, energyCost: 15),
  Trick(id: 'speak', name: 'Speak', requiredLevel: 4, requiredPractices: 10, energyCost: 10),
  Trick(id: 'high_five', name: 'High Five', requiredLevel: 5, requiredPractices: 15, energyCost: 15),
];
