import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../services/progress_service.dart';
import '../models/user_model.dart';
import 'auth/login_screen.dart';
import 'admin/admin_dashboard.dart';
import 'admin/course_management_screen.dart';
import 'settings/settings_screen.dart';
import 'profile/edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserModel? _userProfile;
  UserProgress? _userProgress;
  StreamSubscription<void>? _progressSubscription;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadUserProgress();
    _progressSubscription =
        ProgressService.progressUpdates.listen((_) => _loadUserProgress());
  }

  @override
  void dispose() {
    _progressSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    final authService = context.read<AuthService>();
    if (authService.isLoggedIn) {
      final response = await ApiService.get('/auth/profile');
      if (response.success && response.data != null && mounted) {
        final profile = UserModel.fromJson(response.data);
        setState(() {
          _userProfile = profile;
        });
      }
    }
  }

  Future<void> _loadUserProgress() async {
    final authService = context.read<AuthService>();
    if (!authService.isLoggedIn) return;
    final progress = await ProgressService.getUserProgress();
    if (mounted) {
      setState(() {
        _userProgress = progress;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();
    final userName = authService.currentUserName;
    final userEmail = authService.currentUserEmail;
    final profile = _userProfile;
    final role = profile?.role ?? authService.currentUserRole ?? 'student';
    final progress = _userProgress;
    final isTeacher = role == 'teacher';
    final displayName = userName ?? profile?.displayName ?? 'Người học';

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFF3E8FF),
              Color(0xFFE0F2FE),
              Color(0xFFFCE7F3),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFF8B5CF6),
                        Color(0xFFEC4899),
                        Color(0xFF60A5FA),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Hồ Sơ',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SettingsScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.settings_outlined,
                            color: Colors.white),
                      ),
                      IconButton(
                        onPressed: profile == null
                            ? null
                            : () async {
                                final updated = await Navigator.push<bool>(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        EditProfileScreen(profile: profile),
                                  ),
                                );
                                if (updated == true) {
                                  await _loadUserData();
                                }
                              },
                        icon: const Icon(Icons.edit_outlined,
                            color: Colors.white),
                        tooltip: 'Cập nhật hồ sơ',
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Stack(
                                  children: [
                                    Container(
                                      width: 72,
                                      height: 72,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: LinearGradient(
                                          colors: [
                                            Color(0xFF8B5CF6),
                                            Color(0xFF60A5FA),
                                          ],
                                        ),
                                      ),
                                      child: const Icon(Icons.person,
                                          color: Colors.white, size: 36),
                                    ),
                                    Positioned(
                                      right: 0,
                                      bottom: 0,
                                      child: Container(
                                        width: 28,
                                        height: 28,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: const Color(0xFFE9D5FF),
                                            width: 2,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color:
                                                  Colors.black.withValues(alpha: 0.08),
                                              blurRadius: 6,
                                              offset: const Offset(0, 3),
                                            ),
                                          ],
                                        ),
                                        child: const Icon(Icons.camera_alt,
                                            size: 14,
                                            color: Color(0xFF7C3AED)),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              displayName,
                                              style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          const Icon(Icons.edit,
                                              size: 16, color: Colors.grey),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          _buildRoleBadge(role),
                                          const SizedBox(width: 8),
                                          Text(
                                            role == 'admin'
                                                ? 'Quản trị viên'
                                                : role == 'teacher'
                                                    ? 'Giáo viên'
                                                    : 'Học viên',
                                            style: TextStyle(
                                              color: Colors.grey[600],
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (!isTeacher) ...[
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color:
                                                    const Color(0xFFFDE68A),
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: const Row(
                                                children: [
                                                  Icon(
                                                    Icons.star,
                                                    size: 12,
                                                    color: Color(0xFFB45309),
                                                  ),
                                                  SizedBox(width: 4),
                                                  Text(
                                                    'Cấp 5',
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Color(0xFFB45309),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color:
                                                    const Color(0xFFFED7AA),
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: Row(
                                                children: [
                                                  const Icon(
                                                    Icons.local_fire_department,
                                                    size: 12,
                                                    color: Color(0xFFEA580C),
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    '${progress?.currentStreak ?? 0} ngày',
                                                    style: const TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Color(0xFFEA580C),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _buildInfoRow(
                              Icons.email_outlined,
                              userEmail ?? profile?.email ?? '',
                            ),
                            _buildInfoRow(
                              Icons.phone_outlined,
                              profile?.phoneNumber ?? '',
                            ),
                            _buildInfoRow(
                              Icons.location_on_outlined,
                              profile?.location ?? '',
                            ),
                            _buildInfoRow(
                              Icons.calendar_today_outlined,
                              'Tham gia: ${_formatJoinDate(profile?.createdAt)}',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (!isTeacher) ...[
                        Row(
                          children: [
                            Expanded(
                              child: _buildMetricCard(
                                icon: Icons.timer,
                                value: '${progress?.totalTimeMinutes ?? 0}',
                                label: 'Ngày học',
                                colors: const [
                                  Color(0xFF8B5CF6),
                                  Color(0xFF7C3AED)
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildMetricCard(
                                icon: Icons.emoji_events,
                                value: '${progress?.totalXp ?? 0}',
                                label: 'Điểm',
                                colors: const [
                                  Color(0xFF60A5FA),
                                  Color(0xFF3B82F6)
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildMetricCard(
                                icon: Icons.track_changes,
                                value:
                                    '${progress?.averageScore.toStringAsFixed(0) ?? 0}%',
                                label: 'Trung bình',
                                colors: const [
                                  Color(0xFFF472B6),
                                  Color(0xFFEC4899)
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 12,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.emoji_events,
                                    color: Color(0xFF7C3AED),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  const Expanded(
                                    child: Text(
                                      'Thành tích',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '3/4',
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              GridView.count(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                crossAxisCount: 4,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 0.9,
                                children: [
                                  _buildAchievement(
                                    Icons.local_fire_department,
                                    '7 ngày',
                                    true,
                                    const [
                                      Color(0xFFFB923C),
                                      Color(0xFFEF4444)
                                    ],
                                  ),
                                  _buildAchievement(
                                    Icons.book,
                                    '100 bài',
                                    true,
                                    const [
                                      Color(0xFF60A5FA),
                                      Color(0xFF22D3EE)
                                    ],
                                  ),
                                  _buildAchievement(
                                    Icons.star,
                                    'Điểm cao',
                                    true,
                                    const [
                                      Color(0xFFFDE047),
                                      Color(0xFFF97316)
                                    ],
                                  ),
                                  _buildAchievement(
                                    Icons.emoji_events,
                                    'Hoàn thành',
                                    false,
                                    const [
                                      Color(0xFF8B5CF6),
                                      Color(0xFFEC4899)
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      if (profile?.role == 'admin' ||
                          profile?.role == 'teacher') ...[
                        const SizedBox(height: 16),
                        _buildSectionCard(
                          title: profile?.role == 'teacher'
                              ? 'Giảng viên'
                              : 'Quản trị',
                          icon: Icons.admin_panel_settings_outlined,
                          child: _buildMenuItem(
                            context,
                            profile?.role == 'teacher'
                                ? Icons.book
                                : Icons.admin_panel_settings,
                            profile?.role == 'teacher'
                                ? 'Quản lý khóa học'
                                : 'Bảng điều khiển',
                            profile?.role == 'teacher'
                                ? 'Xem và quản lý khóa học của bạn'
                                : 'Quản lý khóa học và học viên',
                            () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (_) => profile?.role == 'teacher'
                                          ? const CourseManagementScreen()
                                          : const AdminDashboard(),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            await authService.signOut();
                            if (context.mounted) {
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const LoginScreen(),
                                ),
                                (route) => false,
                              );
                            }
                          },
                          icon: const Icon(Icons.logout),
                          label: const Text('Đăng xuất'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFEF4444),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetricCard({
    required IconData icon,
    required String value,
    required String label,
    required List<Color> colors,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: colors),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF7C3AED), size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String value) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: const Color(0xFF7C3AED)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: Colors.grey[700], fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleBadge(String role) {
    String label = 'Học viên';
    Color color = const Color(0xFF60A5FA);
    if (role == 'teacher') {
      label = 'Giáo viên';
      color = const Color(0xFF10B981);
    } else if (role == 'admin') {
      label = 'Quản trị';
      color = const Color(0xFFF59E0B);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  String _formatJoinDate(DateTime? date) {
    if (date == null) return 'Tháng 1, 2025';
    final month = date.month.toString().padLeft(2, '0');
    return 'Tháng $month, ${date.year}';
  }

  Widget _buildAchievement(
    IconData icon,
    String label,
    bool unlocked,
    List<Color> colors,
  ) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            gradient:
                unlocked ? LinearGradient(colors: colors) : null,
            color: unlocked ? null : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(
            icon,
            color: unlocked ? Colors.white : Colors.grey,
            size: 26,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: unlocked ? Colors.grey[700] : Colors.grey,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildMenuItem(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFEDE9FE),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: const Color(0xFF7C3AED)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(color: Colors.grey[600], fontSize: 11),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required String label,
    required Color color,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
