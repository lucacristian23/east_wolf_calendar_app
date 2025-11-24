class Holiday {
  final String id;
  final DateTime startDate;
  final DateTime endDate;
  final String reason;
  final bool isReviewed;
  final bool isApproved;

  Holiday({
    required this.id,
    required this.startDate,
    required this.endDate,
    required this.reason,
    this.isReviewed = false,
    this.isApproved = false,
  });

  Holiday copyWith({
    String? id,
    DateTime? startDate,
    DateTime? endDate,
    String? reason,
    bool? isReviewed,
    bool? isApproved,
  }) {
    return Holiday(
      id: id ?? this.id,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      reason: reason ?? this.reason,
      isReviewed: isReviewed ?? this.isReviewed,
      isApproved: isApproved ?? this.isApproved,
    );
  }
}
