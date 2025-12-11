class HolidayRecord {
  final String id;
  final String userId;
  final String email;
  final String firstName; 
  final String lastName;
  final DateTime startDate;
  final DateTime endDate;
  final String reason;
  final bool isReviewed;
  final bool isApproved;

  HolidayRecord({
    required this.id,
    required this.userId,
     required this.email,
     required this.firstName, // 
    required this.lastName, 
    required this.startDate,
    required this.endDate,
    required this.reason,
    required this.isReviewed,
    required this.isApproved,
  });

 factory HolidayRecord.fromMap(Map<String, dynamic> map, String id) {
  return HolidayRecord(
    id: id,
    userId: map['userId'] ?? '',
    email: map['email'] as String? ?? '',
    firstName: map['firstName'] as String? ?? '',
    lastName: map['lastName'] as String? ?? '',
    startDate: DateTime.parse(map['startDate']),
    endDate: DateTime.parse(map['endDate']),
    reason: map['reason'] ?? '',
    isReviewed: map['isReviewed'] ?? false,
    isApproved: map['isApproved'] ?? false,
  );
}
}