import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../models/attendance.dart';
import '../../providers/employee_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/attendance_card.dart';

class AdminAttendanceRecordsScreen extends StatefulWidget {
  final bool filterToday;

  const AdminAttendanceRecordsScreen({
    Key? key,
    this.filterToday = false,
  }) : super(key: key);

  @override
  State<AdminAttendanceRecordsScreen> createState() => _AdminAttendanceRecordsScreenState();
}

class _AdminAttendanceRecordsScreenState extends State<AdminAttendanceRecordsScreen> {
  final TextEditingController _searchController = TextEditingController();
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    if (widget.filterToday) {
      _selectedDate = DateTime.now();
    }
    _fetchRecords();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchRecords() async {
    final provider = Provider.of<EmployeeProvider>(context, listen: false);
    String? dateStr;
    if (_selectedDate != null) {
      dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate!);
    }
    await provider.loadAttendanceRecords(dateFilter: dateStr);
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppConstants.primaryColor,
              onPrimary: Colors.white,
              onSurface: AppConstants.primaryColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      _fetchRecords();
    }
  }

  void _clearDateFilter() {
    setState(() {
      _selectedDate = null;
    });
    _fetchRecords();
  }

  void _handleSearch(String val) {
    Provider.of<EmployeeProvider>(context, listen: false).searchAttendanceRecords(val);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final employeeProvider = Provider.of<EmployeeProvider>(context);

    return Scaffold(
      backgroundColor: isDark ? AppConstants.darkBg : AppConstants.lightBg,
      appBar: AppBar(
        title: const Text('Attendance Logs'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Filter Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      // Date Selector Button
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _selectDate(context),
                          icon: const Icon(Icons.calendar_month_rounded, size: 18),
                          label: Text(
                            _selectedDate != null
                                ? DateFormat('dd MMM yyyy').format(_selectedDate!)
                                : 'Select Date',
                            style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      // Clear Date filter button
                      if (_selectedDate != null) ...[
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.filter_alt_off_rounded, color: AppConstants.dangerColor),
                          tooltip: 'Clear Date Filter',
                          onPressed: _clearDateFilter,
                          style: IconButton.styleFrom(
                            backgroundColor: AppConstants.dangerColor.withOpacity(0.1),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.all(12),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Search Field
                  TextField(
                    controller: _searchController,
                    onChanged: _handleSearch,
                    style: GoogleFonts.inter(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Search by employee name or status...',
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                _handleSearch('');
                                setState(() {});
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: isDark ? AppConstants.darkCard : Colors.white,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Records log list
            Expanded(
              child: RefreshIndicator(
                onRefresh: _fetchRecords,
                color: AppConstants.accentColor,
                child: employeeProvider.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: AppConstants.accentColor),
                      )
                    : employeeProvider.attendanceRecords.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              SizedBox(height: MediaQuery.of(context).size.height * 0.2),
                              Center(
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.list_alt_rounded,
                                      size: 50,
                                      color: isDark ? Colors.white24 : Colors.grey.shade400,
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      'No attendance records',
                                      style: GoogleFonts.outfit(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: isDark ? AppConstants.darkTextSecondary : AppConstants.lightTextSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _selectedDate != null
                                          ? 'No checks recorded for this date.'
                                          : 'No history records found in Firestore yet.',
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        color: isDark ? AppConstants.darkTextSecondary.withOpacity(0.7) : AppConstants.lightTextSecondary.withOpacity(0.7),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                            itemCount: employeeProvider.attendanceRecords.length,
                            itemBuilder: (context, index) {
                              final Attendance record = employeeProvider.attendanceRecords[index];
                              
                              // We can show employee name label on top of card or inside card
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(left: 4.0, bottom: 4.0, top: 4.0),
                                    child: Row(
                                      children: [
                                        Icon(Icons.person_pin_rounded, size: 16, color: isDark ? Colors.white54 : Colors.black54),
                                        const SizedBox(width: 6),
                                        Text(
                                          record.employeeName,
                                          style: GoogleFonts.outfit(
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                            color: isDark ? AppConstants.darkTextSecondary : AppConstants.lightTextSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  AttendanceCard(attendance: record),
                                  const SizedBox(height: 8),
                                ],
                              );
                            },
                          ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
