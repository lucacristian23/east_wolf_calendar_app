class Holiday {
 final String id; // Appwrite document ID
  final DateTime startDate;
  final DateTime endDate;
  final String reason;

  Holiday({
   required this.id,
    required this.startDate,
    required this.endDate,
    required this.reason,
  });
}
