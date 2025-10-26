class Holiday {
  final DateTime startDate;
  final DateTime endDate;
  final String reason; // new

  Holiday({
    required this.startDate,
    required this.endDate,
    this.reason = '', // default empty
  });
}
