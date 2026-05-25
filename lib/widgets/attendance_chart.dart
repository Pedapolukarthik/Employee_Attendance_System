import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/attendance.dart';
import '../utils/constants.dart';

class AttendanceChart extends StatelessWidget {
  final List<Attendance> attendanceList;

  const AttendanceChart({
    Key? key,
    required this.attendanceList,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Filter last 7 attendance records
    List<Attendance> recentList = attendanceList.length > 7
        ? attendanceList.sublist(0, 7)
        : List.from(attendanceList);
    
    // Reverse to show chronologically from left to right
    recentList = recentList.reversed.toList();

    // Map each record to BarChartGroupData
    List<BarChartGroupData> barGroups = [];
    for (int i = 0; i < recentList.length; i++) {
      final record = recentList[i];
      double hoursWorked = 0.0;
      if (record.checkOut != null) {
        hoursWorked = record.checkOut!.difference(record.checkIn).inMinutes / 60.0;
      } else if (record.status == 'Present') {
        // If logged in but not checked out, show elapsed time or default to 4h for UI representation
        hoursWorked = DateTime.now().difference(record.checkIn).inMinutes / 60.0;
        if (hoursWorked < 0) hoursWorked = 0;
        if (hoursWorked > 12) hoursWorked = 12;
      }

      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: double.parse(hoursWorked.toStringAsFixed(1)),
              gradient: AppConstants.accentGradient,
              width: 14,
              borderRadius: BorderRadius.circular(4),
              backDrawRodData: BackgroundBarChartRodData(
                show: true,
                toY: 12,
                color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.03),
              ),
            ),
          ],
        ),
      );
    }

    // Default empty chart groups if no records
    if (barGroups.isEmpty) {
      for (int i = 0; i < 5; i++) {
        barGroups.add(
          BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: 0,
                color: Colors.transparent,
                width: 14,
                backDrawRodData: BackgroundBarChartRodData(
                  show: true,
                  toY: 12,
                  color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.03),
                ),
              ),
            ],
          ),
        );
      }
    }

    return Container(
      height: 220,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppConstants.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white10 : Colors.black.withOpacity(0.03),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hours Worked (Last 7 Records)',
            style: GoogleFonts.outfit(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: isDark ? AppConstants.darkTextPrimary : AppConstants.lightTextPrimary,
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 12,
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => isDark ? AppConstants.primaryLight : Colors.white,
                    tooltipRoundedRadius: 8,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      String dateLabel = '';
                      if (recentList.isNotEmpty && groupIndex < recentList.length) {
                        dateLabel = DateFormat('dd MMM').format(recentList[groupIndex].checkIn);
                      }
                      return BarTooltipItem(
                        '$dateLabel\n${rod.toY} hrs',
                        GoogleFonts.inter(
                          color: isDark ? Colors.white : AppConstants.primaryColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (double value, TitleMeta meta) {
                        final style = GoogleFonts.inter(
                          color: isDark ? AppConstants.darkTextSecondary : AppConstants.lightTextSecondary,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        );
                        int index = value.toInt();
                        if (recentList.isNotEmpty && index < recentList.length) {
                          String formattedDate = DateFormat('E').format(recentList[index].checkIn); // Mon, Tue
                          return SideTitleWidget(
                            axisSide: meta.axisSide,
                            space: 8,
                            child: Text(formattedDate, style: style),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 4,
                      getTitlesWidget: (double value, TitleMeta meta) {
                        return SideTitleWidget(
                          axisSide: meta.axisSide,
                          space: 8,
                          child: Text(
                            '${value.toInt()}h',
                            style: GoogleFonts.inter(
                              color: isDark ? AppConstants.darkTextSecondary : AppConstants.lightTextSecondary,
                              fontSize: 9,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 4,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05),
                      strokeWidth: 1,
                    );
                  },
                ),
                borderData: FlBorderData(show: false),
                barGroups: barGroups,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
