import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/schedule_provider.dart';
import '../../providers/task_provider.dart';
import '../widgets/stat_card.dart';
import 'statistics_screen.dart';
import 'search_screen.dart';
import 'notification_screen.dart';
import '../../providers/navigation_provider.dart';
import '../../providers/notification_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final schedules = ref.watch(scheduleProvider);
    final tasks = ref.watch(taskProvider);
    
    final activeTasks = tasks.where((t) => t.status != 'Done').length;
    final today = DateFormat('EEEE, d MMMM yyyy', context.locale.toString()).format(DateTime.now());

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 120.0,
            floating: false,
            pinned: true,
            backgroundColor: AppColors.primary,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('StudyFlow', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              background: Container(color: AppColors.primary),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.search, color: Colors.white),
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const SearchScreen()));
                },
              ),
              Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_none, color: Colors.white),
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const NotificationScreen()));
                    },
                  ),
                  if (ref.watch(notificationProvider).any((n) => !n.isRead))
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: AppColors.danger,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        constraints: const BoxConstraints(minWidth: 12, minHeight: 12),
                      ),
                    ),
                ],
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${'greeting'.tr()}, ${user?.name ?? "Mahasiswa"}! 👋',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    today,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          title: 'Mata Kuliah',
                          value: schedules.length.toString(),
                          icon: Icons.book,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          title: 'Tugas Aktif',
                          value: activeTasks.toString(),
                          icon: Icons.assignment,
                          color: AppColors.secondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _buildProgressSection(context),
                  const SizedBox(height: 24),
                  _buildQuickMenu(context, ref),
                  const SizedBox(height: 24),
                  _buildDeadlineSection(context, tasks, ref),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressSection(BuildContext context) {
    final double progressValue = 0.0;
    final int percentage = (progressValue * 100).toInt();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Progress Belajar Minggu Ini', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: progressValue,
              backgroundColor: Colors.grey[200],
              color: AppColors.success,
              minHeight: 10,
              borderRadius: BorderRadius.circular(5),
            ),
            const SizedBox(height: 8),
            Text('$percentage% dari target mingguan tercapai', style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickMenu(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Quick Menu', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 4,
          children: [
            _quickMenuItem(context, 'Tambah Jadwal', Icons.add_task, AppColors.primary, () {
              ref.read(navigationProvider.notifier).state = 1;
            }),
            _quickMenuItem(context, 'Tambah Tugas', Icons.playlist_add, AppColors.secondary, () {
              ref.read(navigationProvider.notifier).state = 2;
            }),
            _quickMenuItem(context, 'Catatan', Icons.note_add, AppColors.warning, () {
              ref.read(navigationProvider.notifier).state = 3;
            }),
            _quickMenuItem(context, 'Statistik', Icons.bar_chart, AppColors.success, () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const StatisticsScreen()));
            }),
          ],
        ),
      ],
    );
  }

  Widget _quickMenuItem(BuildContext context, String title, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.1),
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: 4),
          Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildDeadlineSection(BuildContext context, List tasks, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Deadline Hari Ini', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            TextButton(
              onPressed: () {
                ref.read(navigationProvider.notifier).state = 2;
              },
              child: const Text('Lihat Semua'),
            ),
          ],
        ),
        if (tasks.isEmpty)
          const Center(child: Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('Tidak ada deadline hari ini'),
          ))
        else
          ...tasks.take(2).map((task) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: const Icon(Icons.access_time, color: AppColors.danger),
              title: Text(task.title),
              subtitle: Text(task.deadline),
              trailing: const Icon(Icons.chevron_right),
            ),
          )).toList(),
      ],
    );
  }
}
