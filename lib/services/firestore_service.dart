import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/employee.dart';
import '../models/attendance.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ==========================================
  // EMPLOYEE PORTAL METHODS
  // ==========================================

  // Save/Update Employee (called on Register or Admin Add/Edit)
  Future<void> saveEmployee(Employee employee) async {
    try {
      await _db
          .collection('employees')
          .doc(employee.employeeId)
          .set(employee.toMap(), SetOptions(merge: true));
    } catch (e) {
      throw 'Failed to save employee profile: $e';
    }
  }

  // Get single Employee Details
  Future<Employee?> getEmployee(String employeeId) async {
    try {
      DocumentSnapshot doc =
          await _db.collection('employees').doc(employeeId).get();
      if (doc.exists) {
        return Employee.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw 'Failed to fetch employee details: $e';
    }
  }

  // ==========================================
  // ATTENDANCE PORTAL METHODS
  // ==========================================

  // Check if today's attendance record exists
  Future<Attendance?> getTodayAttendance(String employeeId, String dateStr) async {
    try {
      QuerySnapshot query = await _db
          .collection('attendance')
          .where('employeeId', isEqualTo: employeeId)
          .where('date', isEqualTo: dateStr)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        return Attendance.fromMap(
            query.docs.first.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw 'Error checking today\'s attendance: $e';
    }
  }

  // Mark Check-In
  Future<Attendance> markCheckIn(
      String employeeId, String employeeName, String dateStr) async {
    try {
      // Generate unique attendance ID based on employeeId and date
      String attendanceId = '${employeeId}_$dateStr';

      Attendance attendance = Attendance(
        attendanceId: attendanceId,
        employeeId: employeeId,
        employeeName: employeeName,
        date: dateStr,
        checkIn: DateTime.now(),
        checkOut: null,
        status: 'Present',
      );

      await _db
          .collection('attendance')
          .doc(attendanceId)
          .set(attendance.toMap());

      return attendance;
    } catch (e) {
      throw 'Failed to check in: $e';
    }
  }

  // Mark Check-Out
  Future<void> markCheckOut(String attendanceId, DateTime checkOutTime) async {
    try {
      await _db.collection('attendance').doc(attendanceId).update({
        'checkOut': Timestamp.fromDate(checkOutTime),
      });
    } catch (e) {
      throw 'Failed to check out: $e';
    }
  }

  // Fetch single employee attendance history
  Future<List<Attendance>> getEmployeeAttendanceHistory(String employeeId) async {
    try {
      QuerySnapshot query = await _db
          .collection('attendance')
          .where('employeeId', isEqualTo: employeeId)
          .orderBy('checkIn', descending: true)
          .get();

      return query.docs
          .map((doc) => Attendance.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw 'Failed to fetch attendance history: $e';
    }
  }

  // ==========================================
  // ADMIN DASHBOARD METHODS
  // ==========================================

  // Fetch all employees
  Future<List<Employee>> getAllEmployees() async {
    try {
      QuerySnapshot query = await _db
          .collection('employees')
          .orderBy('name')
          .get();

      return query.docs
          .map((doc) => Employee.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw 'Failed to fetch all employees: $e';
    }
  }

  // Admin delete employee
  Future<void> deleteEmployee(String employeeId) async {
    try {
      // 1. Delete employee document
      await _db.collection('employees').doc(employeeId).delete();

      // 2. Optional: Delete employee attendance records to prevent orphan data
      QuerySnapshot attendanceQuery = await _db
          .collection('attendance')
          .where('employeeId', isEqualTo: employeeId)
          .get();

      WriteBatch batch = _db.batch();
      for (var doc in attendanceQuery.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      throw 'Failed to delete employee: $e';
    }
  }

  // Fetch all attendance records (with optional date filtering)
  Future<List<Attendance>> getAllAttendanceRecords({String? dateFilter}) async {
    try {
      Query query = _db.collection('attendance').orderBy('checkIn', descending: true);

      if (dateFilter != null && dateFilter.isNotEmpty) {
        query = query.where('date', isEqualTo: dateFilter);
      }

      QuerySnapshot snapshot = await query.get();
      return snapshot.docs
          .map((doc) => Attendance.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw 'Failed to fetch attendance records: $e';
    }
  }
}
