import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _soundEnabled = true;
  bool _darkMode = false;
  int _dailyGoal = 15;
  String _appLanguage = 'Tiếng Việt';

  @override
  Widget build(BuildContext context) {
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
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                color: Colors.white,
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Cài đặt',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildSection('Học tập', [
                      _buildSliderTile(
                        'Mục tiêu hàng ngày',
                        '$_dailyGoal phút/ngày',
                        Icons.timer,
                        _dailyGoal.toDouble(),
                        5,
                        60,
                        (value) => setState(() => _dailyGoal = value.round()),
                      ),
                    ]),
                    _buildSection('Thông báo', [
                      _buildSwitchTile(
                        'Thông báo',
                        'Nhận nhắc nhở học tập',
                        Icons.notifications,
                        _notificationsEnabled,
                        (v) => setState(() => _notificationsEnabled = v),
                      ),
                      _buildSwitchTile(
                        'Âm thanh',
                        'Phát âm thanh khi học',
                        Icons.volume_up,
                        _soundEnabled,
                        (v) => setState(() => _soundEnabled = v),
                      ),
                    ]),
                    _buildSection('Giao diện', [
                      _buildSwitchTile(
                        'Chế độ tối',
                        'Giao diện tối cho mắt',
                        Icons.dark_mode,
                        _darkMode,
                        (v) => setState(() => _darkMode = v),
                      ),
                      _buildNavigationTile(
                        'Ngôn ngữ ứng dụng',
                        _appLanguage,
                        Icons.language,
                        () => _showLanguageDialog(),
                      ),
                    ]),
                    _buildSection('Tài khoản', [
                      _buildNavigationTile(
                        'Đổi mật khẩu',
                        '',
                        Icons.lock,
                        () {},
                      ),
                      _buildNavigationTile(
                        'Xóa tài khoản',
                        '',
                        Icons.delete_forever,
                        () {},
                        isDestructive: true,
                      ),
                    ]),
                    _buildSection('Thông tin', [
                      _buildNavigationTile(
                        'Điều khoản sử dụng',
                        '',
                        Icons.description,
                        () {},
                      ),
                      _buildNavigationTile(
                        'Chính sách bảo mật',
                        '',
                        Icons.privacy_tip,
                        () {},
                      ),
                      _buildNavigationTile(
                        'Phiên bản',
                        '1.0.0',
                        Icons.info,
                        () {},
                      ),
                    ]),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF7C3AED),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    IconData icon,
    bool value,
    Function(bool) onChanged,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }

  Widget _buildNavigationTile(
    String title,
    String value,
    IconData icon,
    VoidCallback onTap, {
    bool isDestructive = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
                color: isDestructive
                    ? const Color(0xFFFEE2E2)
                    : const Color(0xFFEDE9FE),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color:
                    isDestructive ? const Color(0xFFEF4444) : const Color(0xFF7C3AED),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: isDestructive ? const Color(0xFFEF4444) : null,
                ),
              ),
            ),
            if (value.isNotEmpty)
              Text(value, style: TextStyle(color: Colors.grey[600])),
            const SizedBox(width: 6),
            Icon(Icons.chevron_right,
                color: isDestructive ? const Color(0xFFEF4444) : Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildSliderTile(
    String title,
    String value,
    IconData icon,
    double current,
    double min,
    double max,
    Function(double) onChanged,
  ) {
    return Column(
      children: [
        Row(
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
              child: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Slider(
            value: current,
            min: min,
            max: max,
            divisions: 11,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Chọn ngôn ngữ'),
        children: ['Tiếng Việt', 'English', '日本語', '한국어'].map((lang) =>
          SimpleDialogOption(
            onPressed: () {
              setState(() => _appLanguage = lang);
              Navigator.pop(context);
            },
            child: Text(lang),
          ),
        ).toList(),
      ),
    );
  }
}
