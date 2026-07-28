import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/app_colors.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Statistik Belajar')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Produktifitas Mingguan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  barGroups: _getBarGroups(),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          const days = ['S', 'S', 'R', 'K', 'J', 'S', 'M'];
                          return Text(days[value.toInt()]);
                        },
                      ),
                    ),
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            const Text('Status Tugas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: [
                    PieChartSectionData(value: 40, color: AppColors.primary, title: 'To Do', radius: 50),
                    PieChartSectionData(value: 30, color: AppColors.secondary, title: 'In Progress', radius: 50),
                    PieChartSectionData(value: 30, color: AppColors.success, title: 'Done', radius: 50),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            const Text('Progress Capaian', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 16),
            _buildStatItem('Tugas Selesai', '12', Icons.check_circle_outline, AppColors.success),
            _buildStatItem('Jadwal Kuliah', '8', Icons.calendar_today, AppColors.primary),
            _buildStatItem('Catatan Dibuat', '24', Icons.note_alt_outlined, AppColors.warning),
          ],
        ),
      ),
    );
  }

  List<BarChartGroupData> _getBarGroups() {
    return [
      BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: 8, color: AppColors.primary)]),
      BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: 10, color: AppColors.primary)]),
      BarChartGroupData(x: 2, barRods: [BarChartRodData(toY: 14, color: AppColors.primary)]),
      BarChartGroupData(x: 3, barRods: [BarChartRodData(toY: 15, color: AppColors.primary)]),
      BarChartGroupData(x: 4, barRods: [BarChartRodData(toY: 13, color: AppColors.primary)]),
      BarChartGroupData(x: 5, barRods: [BarChartRodData(toY: 10, color: AppColors.primary)]),
      BarChartGroupData(x: 6, barRods: [BarChartRodData(toY: 5, color: AppColors.primary)]),
    ];
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(label),
        trailing: Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
      ),
    );
  }
}
