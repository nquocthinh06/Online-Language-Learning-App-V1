import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/admin_service.dart';

class StudentAnalyticsScreen extends StatefulWidget {
  const StudentAnalyticsScreen({super.key});

  @override
  State<StudentAnalyticsScreen> createState() => _StudentAnalyticsScreenState();
}

class _StudentAnalyticsScreenState extends State<StudentAnalyticsScreen> {
  String _selectedFilter = 'Hôm nay';
  final List<String> _filters = ['Hôm nay', '7 ngày', '30 ngày', 'Tất cả'];
  
  bool _isLoading = true;
  Map<String, dynamic> _stats = {};
  List<Map<String, dynamic>> _chartData = [];
  List<Map<String, dynamic>> _popularCourses = [];
  List<Map<String, dynamic>> _recentActivities = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  String _getPeriodParam() {
    switch (_selectedFilter) {
      case 'Hôm nay':
        return 'today';
      case '7 ngày':
        return '7days';
      case '30 ngày':
        return '30days';
      case 'Tất cả':
        return 'all';
      default:
        return 'today';
    }
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    try {
      final period = _getPeriodParam();
      
      // Load all data in parallel
      final results = await Future.wait([
        AdminService.getAnalyticsStats(period: period),
        AdminService.getActivityChart(period: period),
        AdminService.getPopularCourses(limit: 5),
        AdminService.getRecentActivities(limit: 10),
      ]);
      
      if (mounted) {
        setState(() {
          _stats = results[0] as Map<String, dynamic>;
          _chartData = results[1] as List<Map<String, dynamic>>;
          _popularCourses = results[2] as List<Map<String, dynamic>>;
          _recentActivities = results[3] as List<Map<String, dynamic>>;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi tải dữ liệu: $e'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text(
          'Thống kê học viên',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Đang xuất báo cáo...'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            icon: const Icon(Icons.download_outlined),
            tooltip: 'Xuất báo cáo',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Time filter tabs
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _filters.map((filter) {
                    final isSelected = _selectedFilter == filter;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _buildFilterTab(filter, isSelected),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 20),

              // Loading indicator or content
              if (_isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: CircularProgressIndicator(),
                  ),
                )
              else ...[
                // Overview stats - 2x2 Grid
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        icon: Icons.person_add_outlined,
                        iconColor: const Color(0xFF2196F3),
                        value: '+${_getStatValue('newStudents')}',
                        label: 'Học viên mới',
                        change: _getStatChange('newStudents'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        icon: Icons.trending_up,
                        iconColor: const Color(0xFF4CAF50),
                        value: _formatNumber(_getStatValue('activeUsers')),
                        label: 'Hoạt động',
                        change: _getStatChange('activeUsers'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        icon: Icons.check_circle_outline,
                        iconColor: const Color(0xFFFFA726),
                        value: _formatNumber(_getStatValue('lessonsCompleted')),
                        label: 'Bài học hoàn thành',
                        change: _getStatChange('lessonsCompleted'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        icon: Icons.timer_outlined,
                        iconColor: const Color(0xFF9C27B0),
                        value: '${_getStatValue('avgStudyTime')} phút',
                        label: 'Thời gian học TB',
                        change: _getStatChange('avgStudyTime'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // Chart section
                const Text(
                  'Biểu đồ hoạt động',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                _buildChartSection(),
                const SizedBox(height: 28),

                // Popular courses section
                const Text(
                  'Khóa học phổ biến',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                if (_popularCourses.isEmpty)
                  _buildEmptyState('Chưa có dữ liệu khóa học')
                else
                  ..._popularCourses.map((course) => _buildTopCourseItem(
                    course['title'] ?? 'Không tên',
                    course['students'] ?? 0,
                    (course['completionRate'] ?? 0) / 100,
                  )),
                const SizedBox(height: 28),

                // Recent activity section
                const Text(
                  'Hoạt động gần đây',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                if (_recentActivities.isEmpty)
                  _buildEmptyState('Chưa có hoạt động nào')
                else
                  ..._recentActivities.map((activity) => _buildActivityItem(
                    activity['userName'] ?? 'Người dùng',
                    _getActivityDescription(activity),
                    _formatTimeAgo(activity['createdAt']),
                    _getActivityIcon(activity['type']),
                    _getActivityColor(activity['type']),
                  )),
                const SizedBox(height: 20),
              ],
            ],
          ),
        ),
      ),
    );
  }

  int _getStatValue(String key) {
    final stat = _stats[key];
    if (stat is Map<String, dynamic>) {
      return stat['value'] ?? 0;
    }
    return 0;
  }

  int _getStatChange(String key) {
    final stat = _stats[key];
    if (stat is Map<String, dynamic>) {
      return stat['change'] ?? 0;
    }
    return 0;
  }

  String _formatNumber(int value) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}K';
    }
    return NumberFormat('#,###').format(value);
  }

  String _getActivityDescription(Map<String, dynamic> activity) {
    final type = activity['type'] ?? '';
    final lessonTitle = activity['lessonTitle'] ?? '';
    final courseTitle = activity['courseTitle'] ?? '';
    final score = activity['score'] ?? 0;

    switch (type) {
      case 'lesson':
        return 'Hoàn thành bài học "$lessonTitle"';
      case 'quiz':
        return 'Đạt $score điểm trong bài kiểm tra';
      case 'exercise':
        return 'Hoàn thành bài tập trong "$courseTitle"';
      case 'flashcard':
        return 'Học flashcard trong "$courseTitle"';
      default:
        return 'Hoạt động trong ứng dụng';
    }
  }

  String _formatTimeAgo(dynamic dateTime) {
    if (dateTime == null) return '';
    
    DateTime date;
    if (dateTime is String) {
      date = DateTime.tryParse(dateTime) ?? DateTime.now();
    } else {
      return '';
    }

    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 1) {
      return 'Vừa xong';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} phút trước';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} giờ trước';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} ngày trước';
    } else {
      return DateFormat('dd/MM/yyyy').format(date);
    }
  }

  IconData _getActivityIcon(String? type) {
    switch (type) {
      case 'lesson':
        return Icons.check_circle;
      case 'quiz':
        return Icons.star;
      case 'exercise':
        return Icons.fitness_center;
      case 'flashcard':
        return Icons.style;
      default:
        return Icons.school;
    }
  }

  Color _getActivityColor(String? type) {
    switch (type) {
      case 'lesson':
        return const Color(0xFF4CAF50);
      case 'quiz':
        return const Color(0xFFFFA726);
      case 'exercise':
        return const Color(0xFF2196F3);
      case 'flashcard':
        return const Color(0xFF9C27B0);
      default:
        return const Color(0xFF607D8B);
    }
  }

  Widget _buildFilterTab(String label, bool isSelected) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedFilter = label;
          });
          _loadData();
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFE8F5E9) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFF4CAF50)
                  : Colors.grey.shade300,
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isSelected) ...[
                const Icon(
                  Icons.check,
                  size: 18,
                  color: Color(0xFF4CAF50),
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isSelected
                      ? const Color(0xFF2E7D32)
                      : Colors.grey.shade700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
    required int change,
  }) {
    final isPositive = change >= 0;
    final changeText = isPositive ? '+$change%' : '$change%';
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.shade200,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: iconColor, size: 26),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isPositive 
                      ? const Color(0xFFE8F5E9) 
                      : const Color(0xFFFFEBEE),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  changeText,
                  style: TextStyle(
                    color: isPositive 
                        ? const Color(0xFF2E7D32) 
                        : const Color(0xFFC62828),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1A1A),
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 13,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartSection() {
    if (_chartData.isEmpty) {
      return _buildChartPlaceholder();
    }

    // Find max value for scaling
    int maxActivities = 1;
    for (var data in _chartData) {
      final activities = data['activities'] ?? 0;
      if (activities > maxActivities) {
        maxActivities = activities;
      }
    }

    return Container(
      height: 200,
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: _chartData.take(7).map((data) {
                final activities = data['activities'] ?? 0;
                final height = (activities / maxActivities) * 100;
                return _buildChartBar(height.toDouble(), activities);
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Hoạt động học tập theo ngày',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartBar(double height, int value) {
    return Tooltip(
      message: '$value hoạt động',
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            value.toString(),
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            width: 28,
            height: height.clamp(8.0, 100.0),
            decoration: BoxDecoration(
              color: const Color(0xFF4CAF50),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartPlaceholder() {
    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _buildBarPlaceholder(40),
              const SizedBox(width: 12),
              _buildBarPlaceholder(60),
              const SizedBox(width: 12),
              _buildBarPlaceholder(35),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Chưa có dữ liệu hoạt động',
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBarPlaceholder(double height) {
    return Container(
      width: 24,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey.shade400,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 40,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopCourseItem(String name, int students, double completion) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.grey.shade200,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$students học viên',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${(completion * 100).toInt()}%',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: Color(0xFF3949AB),
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: 100,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: completion,
                    minHeight: 6,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFF3949AB),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActivityItem(
    String user,
    String action,
    String time,
    IconData icon,
    Color color,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  action,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            time,
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
