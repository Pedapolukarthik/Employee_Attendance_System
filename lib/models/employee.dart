import 'package:cloud_firestore/cloud_firestore.dart';

class Employee {
  final String employeeId;
  final String name;
  final String email;
  final String department;
  final String role; // 'employee' or 'admin'
  final DateTime createdAt;

  Employee({
    required this.employeeId,
    required this.name,
    required this.email,
    required this.department,
    required this.role,
    required this.createdAt,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'employeeId': employeeId,
      'name': name,
      'email': email,
      'department': department,
      'role': role,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Create Employee object from Firestore document map
  factory Employee.fromMap(Map<String, dynamic> map) {
    return Employee(
      employeeId: map['employeeId'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      department: map['department'] ?? '',
      role: map['role'] ?? 'employee',
      createdAt: map['createdAt'] is Timestamp 
          ? (map['createdAt'] as Timestamp).toDate()
          : map['createdAt'] is String 
              ? DateTime.parse(map['createdAt'])
              : DateTime.now(),
    );
  }

  // Helper method to copy With new values
  Employee copyWith({
    String? employeeId,
    String? name,
    String? email,
    String? department,
    String? role,
    DateTime? createdAt,
  }) {
    return Employee(
      employeeId: employeeId ?? this.employeeId,
      name: name ?? this.name,
      email: email ?? this.email,
      department: department ?? this.department,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
