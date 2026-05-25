import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/attendance_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/attendance_card.dart';

class AttendanceHistoryScreen extends StatefulWidget {
  const AttendanceHistoryScreen({Key? key}) : super(key: key);

  @override
  State<AttendanceHistoryScreen> createState() => _AttendanceHistoryScreenState();
}

class _AttendanceHistoryScreenState extends State<AttendanceHistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedMonth = DateFormat('MM').format(DateTime.now());
  String _selectedYear = DateFormat('yyyy').format(DateTime.now());

  final List<String> _months = [
    '01', '02', '03', '04', '05', '06',
    '07', '08', '09', '10', '11', '12'
  ];

  final List<String> _years = [
    '2024', '2025', '2026', '2027'
  ];

  @override
  void initState() {
    super.initState();
    _fetchHistory();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchHistory() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (auth.currentEmployee != null) {
      await Provider.of<AttendanceProvider>(context, listen: false)
          .loadAttendanceHistory(auth.currentEmployee!.employeeId);
    }
  }

  String _getMonthName(String monthNumber) {
    DateTime tempDate = DateFormat('MM').parse(monthNumber);
    return DateFormat('MMMM').format(tempDate);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    final attendance = Provider.of<AttendanceProvider>(context);

    // Filter local history list based on search and month/year selection
    final filteredHistory = attendance.attendanceHistory.where((record) {
      // Month & Year Filter
      final matchMonth = record.checkIn.month.toString().padLeft(2, '0') == _selectedMonth;
      final matchYear = record.checkIn.year.toString() == _selectedYear;

      // Text Search Filter (Status, day of week, or date string)
      final query = _searchController.text.toLowerCase().trim();
      final matchText = query.isEmpty ||
          record.status.toLowerCase().contains(query) ||
          record.date.contains(query) ||
          DateFormat('EEEE').format(record.checkIn).toLowerCase().contains(query);

      return matchMonth && matchYear && matchText;
    }).toList();

    return Scaffold(
      backgroundColor: isDark ? AppConstants.darkBg : AppConstants.lightBg,
      appBar: AppBar(
        title: const Text('Attendance History'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Filter Panel
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
              child: Column(
                children: [
                  // Dropdown filters for Month and Year
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: isDark ? AppConstants.darkCard : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05),
                            ),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedMonth,
                              items: _months.map((m) {
                                return DropdownMenuItem<String>(
                                  value: m,
                                  child: Text(_getMonthName(m), style: GoogleFonts.inter(fontSize: 14)),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() {
                                    _selectedMonth = val;
                                  });
                                }
                              },
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: isDark ? AppConstants.darkCard : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05),
                            ),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedYear,
                              items: _years.map((y) {
                                return DropdownMenuItem<String>(
                                  value: y,
                                  child: Text(y, style: GoogleFonts.inter(fontSize: 14)),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() {
                                    _selectedYear = val;
                                  });
                                }
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  
                  // Text Search Field
                  TextField(
                    controller: _searchController,
                    onChanged: (val) => setState(() {}),
                    style: GoogleFonts.inter(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Search by Day, Status or Date...',
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 18),
                              onPressed: () {
                                _searchController.clear();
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
            const SizedBox(height: 8),

            // History Log List View
            Expanded(
              child: RefreshIndicator(
                onRefresh: _fetchHistory,
                color: AppConstants.accentColor,
                child: attendance.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppConstants.accentColor,
                        ),
                      )
                    : filteredHistory.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              SizedBox(height: MediaQuery.of(context).size.height * 0.2),
                              Center(
                                child: Column(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: isDark ? AppConstants.darkCard : Colors.white,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.calendar_today_rounded,
                                        size: 40,
                                        color: isDark ? Colors.white24 : Colors.grey.shade400,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      'No records found',
                                      style: GoogleFonts.outfit(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: isDark ? AppConstants.darkTextSecondary : AppConstants.lightTextSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Try changing your filters or searching.',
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
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            itemCount: filteredHistory.length,
                            itemBuilder: (context, index) {
                              return AttendanceCard(attendance: filteredHistory[index]);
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
