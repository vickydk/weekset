/// Who a client connects to. This is all an invite shows before joining.
class TrainerInvite {
  const TrainerInvite({
    required this.token,
    required this.trainerName,
    required this.workplaceName,
  });

  final String token;
  final String trainerName;
  final String workplaceName;
}
