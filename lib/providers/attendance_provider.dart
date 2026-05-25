import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/attendance.dart';
import '../services/firestore_service.dart';

class AttendanceProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  Attendance? _todayAttendance;
  List<Attendance> _attendanceHistory = [];
  bool _isLoading = false;
  String? _errorMessage;

  Attendance? get todayAttendance => _todayAttendance;
  List<Attendance> get attendanceHistory => _attendanceHistory;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Calculates overall attendance percentage for the current month
  double get monthlyAttendancePercentage {
    if (_attendanceHistory.isEmpty) return 0.0;

    final now = DateTime.now();
    // Count days in current month up to today
    int elapsedDays = now.day;
    
    // Count how many present check-ins in current month
    int presentDays = _attendanceHistory.where((record) {
      return record.checkIn.month == now.month &&
          record.checkIn.year == now.year &&
          record.status == 'Present';
    }).length;

    if (elapsedDays == 0) return 0.0;
    return (presentDays / elapsedDays * 100).clamp(0.0, 100.0);
  }

  // Load today's attendance record
  Future<void> loadTodayAttendance(String employeeId) async {
    _setLoading(true);
    _clearError();
    try {
      String todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
      _todayAttendance =
          await _firestoreService.getTodayAttendance(employeeId, todayStr);
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Load employee history
  Future<void> loadAttendanceHistory(String employeeId) async {
    _setLoading(true);
    _clearError();
    try {
      _attendanceHistory =
          await _firestoreService.getEmployeeAttendanceHistory(employeeId);
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Double loader (Today + History)
  Future<void> loadDashboardData(String employeeId) async {
    _setLoading(true);
    _clearError();
    try {
      String todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
      
      // Async requests running in parallel
      final results = await Future.wait([
        _firestoreService.getTodayAttendance(employeeId, todayStr),
        _firestoreService.getEmployeeAttendanceHistory(employeeId),
      ]);

      _todayAttendance = results[0] as Attendance?;
      _attendanceHistory = results[1] as List<Attendance>;
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Mark Check In
  Future<bool> checkIn(String employeeId, String employeeName) async {
    _setLoading(true);
    _clearError();
    try {
      String todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
      
      // Safety check: ensure they haven't already checked in
      Attendance? existing = await _firestoreService.getTodayAttendance(employeeId, todayStr);
      if (existing != null) {
        _todayAttendance = existing;
        _setError("Already checked in for today.");
        _setLoading(false);
        return false;
      }

      Attendance record = await _firestoreService.markCheckIn(
          employeeId, employeeName, todayStr);
      _todayAttendance = record;
      
      // Add to local history list at index 0 (descending order)
      _attendanceHistory.insert(0, record);
      
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Mark Check Out
  Future<bool> checkOut() async {
    if (_todayAttendance == null) {
      _setError("No active check-in record found for today.");
      return false;
    }
    
    _setLoading(true);
    _clearError();
    try {
      DateTime checkOutTime = DateTime.now();
      await _firestoreService.markCheckOut(_todayAttendance!.attendanceId, checkOutTime);
      
      // Update local states
      _todayAttendance = _todayAttendance!.copyWith(checkOut: checkOutTime);
      
      // Update inside history list
      int index = _attendanceHistory.indexWhere(
          (a) => a.attendanceId == _todayAttendance!.attendanceId);
      if (index != -1) {
        _attendanceHistory[index] = _todayAttendance!;
      }
      
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Helpers
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
