class NotificationState {
  const NotificationState({required this.enabled});

  final bool enabled;

  factory NotificationState.stub() => const NotificationState(enabled: false);
}
