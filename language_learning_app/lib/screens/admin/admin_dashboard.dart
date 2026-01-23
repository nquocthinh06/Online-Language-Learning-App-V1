import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../auth/login_screen.dart';
import 'course_management_screen.dart';
import 'student_analytics_screen.dart';
import 'user_management_screen.dart';
import 'content_moderation_screen.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();
    final role = authService.currentUserRole ?? 'student';
    final displayName = authService.currentUserName ?? 'Người dùng';
    final isAdmin = role == 'admin';
    final isTeacher = role == 'teacher';
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final stats = <_StatItem>[
      _StatItem(
        icon: Icons.people,
        value: '1,250',
        label: 'Học viên',
        color: Colors.blue,
      ),
      _StatItem(
        icon: Icons.book,
        value: '25',
        label: 'Khóa học',
        color: Colors.green,
      ),
      _StatItem(
        icon: Icons.school,
        value: '156',
        label: 'Bài học',
        color: Colors.orange,
      ),
      _StatItem(
        icon: Icons.trending_up,
        value: '89%',
        label: 'Tỷ lệ hoàn thành',
        color: Colors.purple,
        progress: 0.89,
      ),
    ];
    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: Text(isTeacher ? 'Bảng điều khiển' : 'Quản trị'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Đăng xuất',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await context.read<AuthService>().signOut();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (_) => false,
                );
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      isAdmin
                          ? Icons.admin_panel_settings
                          : Icons.workspace_premium,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Xin chào, $displayName',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isAdmin
                              ? 'Bạn đang ở chế độ Quản trị viên'
                              : 'Quản lý nội dung khóa học của bạn',
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onPrimaryContainer.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      isAdmin ? 'Admin' : 'Teacher',
                      style: textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (isAdmin) ...[
              _buildSectionTitle(
                context,
                'Tổng quan',
                subtitle: 'Số liệu cập nhật nhanh',
              ),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.35,
                children: stats
                    .map((stat) => _buildStatCard(context, stat))
                    .toList(),
              ),
              const SizedBox(height: 24),
            ] else ...[
              _buildSectionTitle(
                context,
                'Tổng quan',
                subtitle: 'Các công việc quan trọng của bạn',
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceVariant.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: colorScheme.outlineVariant.withOpacity(0.6),
                  ),
                ),
                child: Text(
                  'Tập trung quản lý khóa học, bài học và nội dung đang chờ duyệt.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],

            _buildSectionTitle(context, 'Quản lý'),
            const SizedBox(height: 12),

            _buildMenuCard(
              context,
              icon: Icons.book,
              title: 'Quản lý khóa học',
              subtitle: 'Thêm, sửa, xóa khóa học và bài học',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CourseManagementScreen(),
                  ),
                );
              },
            ),
            if (isAdmin)
              _buildMenuCard(
                context,
                icon: Icons.analytics,
                title: 'Thống kê học viên',
                subtitle: 'Xem báo cáo và phân tích',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const StudentAnalyticsScreen(),
                    ),
                  );
                },
              ),
            if (isAdmin)
              _buildMenuCard(
                context,
                icon: Icons.people,
                title: 'Quản lý người dùng',
                subtitle: 'Xem và quản lý tài khoản',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const UserManagementScreen(),
                    ),
                  );
                },
              ),
            if (isAdmin)
              _buildMenuCard(
                context,
                icon: Icons.notifications,
                title: 'Duyệt nội dung',
                subtitle: 'Phê duyệt khóa học, bài học, câu hỏi',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ContentModerationScreen(),
                    ),
                  );
                },
              ),
            if (isAdmin)
              _buildMenuCard(
                context,
                icon: Icons.settings,
                title: 'Cài đặt hệ thống',
                subtitle: 'Cấu hình ứng dụng',
                onTap: () {},
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(
    BuildContext context,
    String title, {
    String? subtitle,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStatCard(BuildContext context, _StatItem stat) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: stat.color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: stat.color.withOpacity(0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(stat.icon, color: stat.color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            stat.value,
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: stat.color,
            ),
          ),
          Text(
            stat.label,
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          if (stat.progress != null) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: stat.progress!.clamp(0, 1),
                minHeight: 6,
                backgroundColor: colorScheme.surface,
                valueColor: AlwaysStoppedAnimation<Color>(stat.color),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.outlineVariant.withOpacity(0.6)),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: colorScheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: colorScheme.outline),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatItem {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final double? progress;

  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    this.progress,
  });
}
