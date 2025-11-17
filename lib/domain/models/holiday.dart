class Holiday {
  final String id; // Appwrite document ID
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
    this.isReviewed = false, // default to false
    this.isApproved = false, // default to false
  });

  // Optional: create from Appwrite document
  factory Holiday.fromMap(Map<String, dynamic> map, String id) {
    return Holiday(
      id: id,
      startDate: DateTime.parse(map['startDate']),
      endDate: DateTime.parse(map['endDate']),
      reason: map['reason'] ?? '',
      isReviewed: map['isReviewed'] ?? false,
      isApproved: map['isApproved'] ?? false,
    );
  }

  // Optional: convert to map for Appwrite updates
  Map<String, dynamic> toMap() {
    return {
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'reason': reason,
      'isReviewed': isReviewed,
      'isApproved': isApproved,
    };
  }

  // ✅ Corrected: copyWith is INSIDE the class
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
