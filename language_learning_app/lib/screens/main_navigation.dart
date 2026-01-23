import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/progress_service.dart';
import 'home_screen.dart';
import 'quiz_screen.dart';
import 'profile_screen.dart';
import 'admin/course_management_screen.dart';
import 'chat/chat_list_screen.dart';

class _NavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation>
    with WidgetsBindingObserver {
  int _currentIndex = 0;
  DateTime? _sessionStart;
  Timer? _activityTimer;
  late final String _userRole;

  late List<Widget> _screens;
  late List<_NavItem> _navItems;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: _buildBottomNav(context),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _sessionStart = DateTime.now();
    _activityTimer = Timer.periodic(
      const Duration(seconds: 60),
      (_) => _flushSessionTime(),
    );

    final authService = context.read<AuthService>();
    _userRole = authService.currentUserRole ?? 'student';

    final isTeacher = _userRole == 'teacher';

    _screens =
        isTeacher
            ? [
              const CourseManagementScreen(),
              const ChatListScreen(
                targetRole: 'student',
                title: 'Chat học viên',
                searchHint: 'Tìm học viên...',
                emptyMessage: 'Chưa có học viên để chat.',
              ),
              const ProfileScreen(),
            ]
            : [
              const HomeScreen(),
              const ChatListScreen(),
              const QuizScreen(),
              const ProfileScreen(),
            ];

    _navItems =
        isTeacher
            ? const [
              _NavItem(
                label: 'Quản lý',
                icon: Icons.dashboard_customize_outlined,
                activeIcon: Icons.dashboard_customize,
              ),
              _NavItem(
                label: 'Chat',
                icon: Icons.chat_bubble_outline,
                activeIcon: Icons.chat_bubble,
              ),
              _NavItem(
                label: 'Hồ sơ',
                icon: Icons.person_outline,
                activeIcon: Icons.person,
              ),
            ]
            : const [
              _NavItem(
                label: 'Trang chủ',
                icon: Icons.home_outlined,
                activeIcon: Icons.home,
              ),
              _NavItem(
                label: 'Chat',
                icon: Icons.chat_bubble_outline,
                activeIcon: Icons.chat_bubble,
              ),
              _NavItem(
                label: 'Kiểm tra',
                icon: Icons.quiz_outlined,
                activeIcon: Icons.quiz,
              ),
              _NavItem(
                label: 'Hồ sơ',
                icon: Icons.person_outline,
                activeIcon: Icons.person,
              ),
            ];
  }
  // ... existing code ...

  @override
  void dispose() {
    _flushSessionTime();
    _activityTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _flushSessionTime();
    } else if (state == AppLifecycleState.resumed) {
      _sessionStart = DateTime.now();
    }
  }

  Future<void> _flushSessionTime() async {
    final authService = context.read<AuthService>();
    if (!authService.isLoggedIn) return;
    final start = _sessionStart;
    if (start == null) return;
    final elapsedSeconds = DateTime.now().difference(start).inSeconds;
    if (elapsedSeconds < 5) return;
    _sessionStart = DateTime.now();
    await ProgressService.logActivity(
      activityType: 'app',
      timeSpentSeconds: elapsedSeconds,
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            children: List.generate(_navItems.length, (index) {
              final item = _navItems[index];
              final isActive = _currentIndex == index;
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _currentIndex = index;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      gradient:
                          isActive
                              ? const LinearGradient(
                                colors: [Color(0xFFEDE9FE), Color(0xFFFCE7F3)],
                              )
                              : null,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (isActive)
                          Positioned(
                            top: 2,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              width: 4,
                              height: 4,
                              decoration: const BoxDecoration(
                                color: Color(0xFF7C3AED),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 250),
                              switchInCurve: Curves.easeOutBack,
                              switchOutCurve: Curves.easeIn,
                              transitionBuilder: (child, animation) {
                                return ScaleTransition(
                                  scale: Tween<double>(
                                    begin: 0.9,
                                    end: 1.0,
                                  ).animate(animation),
                                  child: FadeTransition(
                                    opacity: animation,
                                    child: child,
                                  ),
                                );
                              },
                              child: Container(
                                key: ValueKey<bool>(isActive),
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color:
                                      isActive
                                          ? const Color(0xFF7C3AED)
                                          : Colors.grey.shade200,
                                  shape: BoxShape.circle,
                                  boxShadow:
                                      isActive
                                          ? [
                                            BoxShadow(
                                              color: const Color(
                                                0xFF7C3AED,
                                              ).withValues(alpha: 0.25),
                                              blurRadius: 10,
                                              offset: const Offset(0, 4),
                                            ),
                                          ]
                                          : null,
                                ),
                                child: Icon(
                                  isActive ? item.activeIcon : item.icon,
                                  size: 20,
                                  color:
                                      isActive
                                          ? Colors.white
                                          : Colors.grey.shade600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 200),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight:
                                    isActive
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                color:
                                    isActive
                                        ? const Color(0xFF7C3AED)
                                        : Colors.grey.shade600,
                              ),
                              child: Text(item.label),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
