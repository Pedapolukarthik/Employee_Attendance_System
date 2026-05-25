import 'package:cloud_firestore/cloud_firestore.dart';

class Attendance {
  final String attendanceId;
  final String employeeId;
  final String employeeName;
  final String date; // YYYY-MM-DD
  final DateTime checkIn;
  final DateTime? checkOut;
  final String status; // 'Present' or 'Absent'

  Attendance({
    required this.attendanceId,
    required this.employeeId,
    required this.employeeName,
    required this.date,
    required this.checkIn,
    this.checkOut,
    required this.status,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'attendanceId': attendanceId,
      'employeeId': employeeId,
      'employeeName': employeeName,
      'date': date,
      'checkIn': Timestamp.fromDate(checkIn),
      'checkOut': checkOut != null ? Timestamp.fromDate(checkOut!) : null,
      'status': status,
    };
  }

  // Create Attendance object from Firestore map
  factory Attendance.fromMap(Map<String, dynamic> map) {
    return Attendance(
      attendanceId: map['attendanceId'] ?? '',
      employeeId: map['employeeId'] ?? '',
      employeeName: map['employeeName'] ?? '',
      date: map['date'] ?? '',
      checkIn: map['checkIn'] is Timestamp 
          ? (map['checkIn'] as Timestamp).toDate()
          : DateTime.now(),
      checkOut: map['checkOut'] is Timestamp 
          ? (map['checkOut'] as Timestamp).toDate()
          : null,
      status: map['status'] ?? 'Present',
    );
  }

  // CopyWith helper
  Attendance copyWith({
    String? attendanceId,
    String? employeeId,
    String? employeeName,
    String? date,
    DateTime? checkIn,
    DateTime? checkOut,
    String? status,
  }) {
    return Attendance(
      attendanceId: attendanceId ?? this.attendanceId,
      employeeId: employeeId ?? this.employeeId,
      employeeName: employeeName ?? this.employeeName,
      date: date ?? this.date,
      checkIn: checkIn ?? this.checkIn,
      checkOut: checkOut ?? this.checkOut,
      status: status ?? this.status,
    );
  }
}
