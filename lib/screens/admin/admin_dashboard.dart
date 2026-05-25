import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/employee_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/stats_card.dart';
import '../../widgets/attendance_chart.dart';
import '../login_screen.dart';
import 'employee_list_screen.dart';
import 'add_edit_employee_screen.dart';
import 'admin_attendance_records_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({Key? key}) : super(key: key);

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  @override
  void initState() {
    super.initState();
    // Load admin metrics on startup
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<EmployeeProvider>(context, listen: false).loadAdminData();
    });
  }

  Future<void> _handleRefresh() async {
    await Provider.of<EmployeeProvider>(context, listen: false).loadAdminData();
  }

  Future<void> _handleLogout() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    await auth.logout();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    final employeeProvider = Provider.of<EmployeeProvider>(context);
    final auth = Provider.of<AuthProvider>(context);

    // Calculate admin dashboard metrics
    final totalEmployeesCount = employeeProvider.allRawEmployees.length;
    
    final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    
    // Find active check ins today
    final checkedInTodayList = employeeProvider.allRawAttendanceRecords
        .where((record) => record.date == todayStr && record.status == 'Present')
        .toList();
    
    final checkedInCount = checkedInTodayList.length;
    
    double attendanceRateToday = 0.0;
    if (totalEmployeesCount > 0) {
      attendanceRateToday = (checkedInCount / totalEmployeesCount) * 100;
    }

    return Scaffold(
      backgroundColor: isDark ? AppConstants.darkBg : AppConstants.lightBg,
      appBar: AppBar(
        title: Text(
          'Admin Portal',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _handleRefresh,
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: AppConstants.dangerColor),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('Admin Log Out', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
                  content: Text('Are you sure you want to log out of the admin panel?', style: GoogleFonts.inter()),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text('Cancel', style: GoogleFonts.inter(color: Colors.grey)),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        _handleLogout();
                      },
                      child: Text('Log Out', style: GoogleFonts.inter(color: AppConstants.dangerColor, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _handleRefresh,
        color: AppConstants.accentColor,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Header
              Text(
                'Welcome, ${auth.currentEmployee?.name ?? "Administrator"}',
                style: GoogleFonts.outfit(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Company attendance overview for today, ${DateFormat('dd MMMM yyyy').format(DateTime.now())}',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: isDark ? AppConstants.darkTextSecondary : AppConstants.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 20),

              // KPI Stats Grid
              Row(
                children: [
                  Expanded(
                    child: StatsCard(
                      title: 'Total Staff',
                      value: '$totalEmployeesCount',
                      icon: Icons.people_outline_rounded,
                      iconColor: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatsCard(
                      title: 'Active Today',
                      value: '$checkedInCount',
                      icon: Icons.directions_walk_rounded,
                      iconColor: AppConstants.accentColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatsCard(
                      title: 'Today\'s Rate',
                      value: '${attendanceRateToday.toStringAsFixed(0)}%',
                      icon: Icons.pie_chart_outline_rounded,
                      iconColor: AppConstants.warningColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Shortcuts Menu Panel
              Text(
                'Quick Tasks',
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.1,
                children: [
                  _buildShortcutCard(
                    context: context,
                    icon: Icons.person_search_rounded,
                    title: 'Employees',
                    color: Colors.blueAccent,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const EmployeeListScreen()),
                      );
                    },
                    isDark: isDark,
                  ),
                  _buildShortcutCard(
                    context: context,
                    icon: Icons.assignment_rounded,
                    title: 'Attendance Logs',
                    color: AppConstants.accentColor,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const AdminAttendanceRecordsScreen()),
                      );
                    },
                    isDark: isDark,
                  ),
                  _buildShortcutCard(
                    context: context,
                    icon: Icons.person_add_alt_1_rounded,
                    title: 'Add Employee',
                    color: AppConstants.warningColor,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const AddEditEmployeeScreen()),
                      );
                    },
                    isDark: isDark,
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Chart view
              if (employeeProvider.allRawAttendanceRecords.isNotEmpty) ...[
                AttendanceChart(attendanceList: employeeProvider.allRawAttendanceRecords),
                const SizedBox(height: 24),
              ],

              // Today's Recent Check-ins List
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Checked In Today',
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AdminAttendanceRecordsScreen(filterToday: true),
                        ),
                      );
                    },
                    child: Text(
                      'View All',
                      style: GoogleFonts.inter(
                        color: AppConstants.accentColor,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              if (employeeProvider.isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: CircularProgressIndicator(color: AppConstants.accentColor),
                  ),
                )
              else if (checkedInTodayList.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: isDark ? AppConstants.darkCard : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      'No check-ins logged today yet.',
                      style: GoogleFonts.inter(color: Colors.grey),
                    ),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: checkedInTodayList.length > 5 ? 5 : checkedInTodayList.length,
                  itemBuilder: (context, index) {
                    final record = checkedInTodayList[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: isDark ? Colors.white10 : Colors.black.withOpacity(0.02)),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppConstants.accentColor.withOpacity(0.1),
                          child: Text(
                            record.employeeName.isNotEmpty ? record.employeeName[0].toUpperCase() : 'E',
                            style: GoogleFonts.outfit(color: AppConstants.accentColor, fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Text(
                          record.employeeName,
                          style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        subtitle: Text(
                          'Checked in: ${DateFormat('hh:mm a').format(record.checkIn)}',
                          style: GoogleFonts.inter(fontSize: 12),
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: record.checkOut != null
                                ? AppConstants.accentColor.withOpacity(0.1)
                                : AppConstants.warningColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            record.checkOut != null ? 'Completed' : 'Working',
                            style: GoogleFonts.inter(
                              color: record.checkOut != null ? AppConstants.accentColor : AppConstants.warningColor,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShortcutCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isDark ? Colors.white10 : Colors.black.withOpacity(0.03),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 24,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppConstants.darkTextPrimary : AppConstants.lightTextPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
