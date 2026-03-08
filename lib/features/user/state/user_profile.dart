class UserProfile {
  const UserProfile({
    required this.id,
    required this.displayName,
  });

  final String id;
  final String displayName;

  factory UserProfile.stub() => const UserProfile(id: 'local-user', displayName: 'Player');
}
