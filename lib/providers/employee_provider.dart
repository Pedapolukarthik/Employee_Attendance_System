import 'package:flutter/material.dart';
import '../models/employee.dart';
import '../models/attendance.dart';
import '../services/firestore_service.dart';

class EmployeeProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<Employee> _employees = [];
  List<Employee> _filteredEmployees = [];
  
  List<Attendance> _attendanceRecords = [];
  List<Attendance> _filteredAttendanceRecords = [];
  
  bool _isLoading = false;
  String? _errorMessage;

  List<Employee> get employees => _filteredEmployees;
  List<Employee> get allRawEmployees => _employees;
  List<Attendance> get attendanceRecords => _filteredAttendanceRecords;
  List<Attendance> get allRawAttendanceRecords => _attendanceRecords;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Load all employees and all attendance logs
  Future<void> loadAdminData() async {
    _setLoading(true);
    _clearError();
    try {
      final results = await Future.wait([
        _firestoreService.getAllEmployees(),
        _firestoreService.getAllAttendanceRecords(),
      ]);

      _employees = results[0] as List<Employee>;
      _filteredEmployees = List.from(_employees);

      _attendanceRecords = results[1] as List<Attendance>;
      _filteredAttendanceRecords = List.from(_attendanceRecords);

      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Reload employees list
  Future<void> loadEmployees() async {
    _setLoading(true);
    _clearError();
    try {
      _employees = await _firestoreService.getAllEmployees();
      _filteredEmployees = List.from(_employees);
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Reload all attendance records
  Future<void> loadAttendanceRecords({String? dateFilter}) async {
    _setLoading(true);
    _clearError();
    try {
      _attendanceRecords = await _firestoreService.getAllAttendanceRecords(dateFilter: dateFilter);
      _filteredAttendanceRecords = List.from(_attendanceRecords);
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Search employees by name or department or email
  void searchEmployees(String query) {
    if (query.trim().isEmpty) {
      _filteredEmployees = List.from(_employees);
    } else {
      String q = query.toLowerCase().trim();
      _filteredEmployees = _employees.where((emp) {
        return emp.name.toLowerCase().contains(q) ||
            emp.email.toLowerCase().contains(q) ||
            emp.department.toLowerCase().contains(q);
      }).toList();
    }
    notifyListeners();
  }

  // Search/Filter attendance logs by Employee Name or Department
  void searchAttendanceRecords(String query) {
    if (query.trim().isEmpty) {
      _filteredAttendanceRecords = List.from(_attendanceRecords);
    } else {
      String q = query.toLowerCase().trim();
      _filteredAttendanceRecords = _attendanceRecords.where((rec) {
        return rec.employeeName.toLowerCase().contains(q) ||
            rec.date.contains(q) ||
            rec.status.toLowerCase().contains(q);
      }).toList();
    }
    notifyListeners();
  }

  // Filter attendance logs by exact Date
  Future<void> filterAttendanceByDate(String? dateStr) async {
    _setLoading(true);
    _clearError();
    try {
      _attendanceRecords = await _firestoreService.getAllAttendanceRecords(dateFilter: dateStr);
      _filteredAttendanceRecords = List.from(_attendanceRecords);
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Admin add employee profile metadata directly to Firestore
  Future<bool> addEmployee(Employee employee) async {
    _setLoading(true);
    _clearError();
    try {
      await _firestoreService.saveEmployee(employee);
      
      // Update local listing
      _employees.add(employee);
      _filteredEmployees = List.from(_employees);
      
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Admin update employee details
  Future<bool> editEmployee(Employee employee) async {
    _setLoading(true);
    _clearError();
    try {
      await _firestoreService.saveEmployee(employee);
      
      // Update locally
      int idx = _employees.indexWhere((e) => e.employeeId == employee.employeeId);
      if (idx != -1) {
        _employees[idx] = employee;
        _filteredEmployees = List.from(_employees);
      }
      
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Admin delete employee and their attendance records
  Future<bool> deleteEmployee(String employeeId) async {
    _setLoading(true);
    _clearError();
    try {
      await _firestoreService.deleteEmployee(employeeId);
      
      // Update locally
      _employees.removeWhere((e) => e.employeeId == employeeId);
      _filteredEmployees = List.from(_employees);
      
      _attendanceRecords.removeWhere((a) => a.employeeId == employeeId);
      _filteredAttendanceRecords = List.from(_attendanceRecords);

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
