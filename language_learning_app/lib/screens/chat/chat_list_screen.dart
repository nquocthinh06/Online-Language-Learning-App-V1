import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../models/chat_contact.dart';
import '../../services/auth_service.dart';
import '../../services/chat_service.dart';
import 'chat_screen.dart';

/// Màn hình danh sách chat với phân quyền đầy đủ
class ChatListScreen extends StatefulWidget {
  final String? targetRole;
  final String title;
  final String searchHint;
  final String emptyMessage;

  const ChatListScreen({
    super.key,
    this.targetRole,
    this.title = 'Tin nhắn',
    this.searchHint = 'Tìm kiếm...',
    this.emptyMessage = 'Chưa có cuộc trò chuyện nào.',
  });

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final List<ChatContact> _contacts = [];
  final List<ChatContact> _pinnedContacts = [];
  Timer? _refreshTimer;
  bool _isLoading = true;
  bool _isSearching = false;
  String? _error;
  int _totalUnread = 0;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // User info
  late String _userRole;
  late String _userId;
  late String _userName;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    );

    final authService = context.read<AuthService>();
    _userRole = authService.currentUserRole ?? 'student';
    _userId = authService.userId;
    _userName = authService.currentUserName ?? 'User';

    _loadContacts();
    _loadUnreadCount();
    
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) {
        _loadContacts(silent: true);
        _loadUnreadCount();
      },
    );
    
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _searchController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    if (_searchController.text.isEmpty) {
      setState(() => _isSearching = false);
      _loadContacts(silent: true);
    } else {
      _performSearch();
    }
  }

  Future<void> _performSearch() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    setState(() => _isSearching = true);
    
    try {
      final results = await ChatService.searchContacts(
        query: query,
        role: widget.targetRole,
      );
      if (!mounted) return;
      setState(() {
        _contacts
          ..clear()
          ..addAll(results);
        _isSearching = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSearching = false);
    }
  }

  Future<void> _loadContacts({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }
    try {
      final contacts = await ChatService.getContacts(role: widget.targetRole);
      if (!mounted) return;
      
      // Separate pinned and regular contacts
      final pinned = contacts.where((c) => c.isPinned).toList();
      final regular = contacts.where((c) => !c.isPinned).toList();
      
      setState(() {
        _pinnedContacts
          ..clear()
          ..addAll(pinned);
        _contacts
          ..clear()
          ..addAll(regular);
        _isLoading = false;
      });
      _animationController.forward(from: 0);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Không thể tải danh sách chat';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadUnreadCount() async {
    try {
      final count = await ChatService.getTotalUnreadCount();
      if (!mounted) return;
      setState(() => _totalUnread = count);
    } catch (_) {}
  }

  List<ChatContact> get _filteredContacts {
    final keyword = _searchController.text.trim().toLowerCase();
    if (keyword.isEmpty) return _contacts;
    return _contacts
        .where((contact) =>
            contact.displayName.toLowerCase().contains(keyword) ||
            (contact.lastMessage ?? '').toLowerCase().contains(keyword))
        .toList();
  }

  bool get _isTeacher => _userRole == 'teacher';
  bool get _isAdmin => _userRole == 'admin';
  bool get _isStudent => _userRole == 'student';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSearchBar(),
            if (_isTeacher) _buildTeacherQuickActions(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadContacts,
                color: const Color(0xFF7C3AED),
                child: _buildBody(),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _buildFAB(),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _buildRoleBadge(),
                    const SizedBox(width: 8),
                    Text(
                      '${_contacts.length + _pinnedContacts.length} cuộc trò chuyện',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                    if (_totalUnread > 0) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$_totalUnread chưa đọc',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          _buildHeaderActions(),
        ],
      ),
    );
  }

  Widget _buildRoleBadge() {
    Color color;
    String label;
    IconData icon;

    switch (_userRole) {
      case 'teacher':
        color = const Color(0xFF10B981);
        label = 'Giảng viên';
        icon = Icons.school_rounded;
        break;
      case 'admin':
        color = const Color(0xFFF59E0B);
        label = 'Quản trị';
        icon = Icons.admin_panel_settings_rounded;
        break;
      default:
        color = const Color(0xFF7C3AED);
        label = 'Học viên';
        icon = Icons.person_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withOpacity(0.8)],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderActions() {
    return Row(
      children: [
        if (_isAdmin || _isTeacher)
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF7C3AED).withOpacity(0.1),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: IconButton(
              icon: const Icon(
                Icons.campaign_rounded,
                color: Color(0xFFF59E0B),
              ),
              onPressed: _showBroadcastDialog,
              tooltip: 'Gửi thông báo',
            ),
          ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF7C3AED).withOpacity(0.1),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: IconButton(
            icon: const Icon(
              Icons.refresh_rounded,
              color: Color(0xFF7C3AED),
            ),
            onPressed: _loadContacts,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: widget.searchHint,
          hintStyle: TextStyle(
            color: Colors.grey.shade400,
            fontSize: 15,
          ),
          prefixIcon: _isSearching
              ? Container(
                  padding: const EdgeInsets.all(12),
                  child: const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF7C3AED),
                    ),
                  ),
                )
              : Icon(Icons.search_rounded, color: Colors.grey.shade400),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: Icon(
                    Icons.clear_rounded,
                    color: Colors.grey.shade400,
                    size: 20,
                  ),
                  onPressed: () {
                    _searchController.clear();
                    _loadContacts(silent: true);
                  },
                )
              : null,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildTeacherQuickActions() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildQuickActionChip(
              icon: Icons.people_rounded,
              label: 'Học viên của tôi',
              onTap: _showMyStudents,
            ),
            const SizedBox(width: 8),
            _buildQuickActionChip(
              icon: Icons.bar_chart_rounded,
              label: 'Thống kê',
              onTap: _showStatistics,
            ),
            const SizedBox(width: 8),
            _buildQuickActionChip(
              icon: Icons.settings_rounded,
              label: 'Cài đặt',
              onTap: _showChatSettings,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionChip({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: const Color(0xFF7C3AED)),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF374151),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading && _contacts.isEmpty && _pinnedContacts.isEmpty) {
      return _buildLoadingState();
    }

    if (_error != null && _contacts.isEmpty && _pinnedContacts.isEmpty) {
      return _buildErrorState();
    }

    if (_contacts.isEmpty && _pinnedContacts.isEmpty) {
      return _buildEmptyState();
    }

    return FadeTransition(
      opacity: _fadeAnimation,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
        children: [
          // Pinned conversations
          if (_pinnedContacts.isNotEmpty) ...[
            _buildSectionHeader('Đã ghim', Icons.push_pin_rounded),
            ..._pinnedContacts.asMap().entries.map(
                  (e) => _buildContactCard(e.value, e.key, isPinned: true),
                ),
            const SizedBox(height: 16),
          ],
          
          // All conversations
          if (_contacts.isNotEmpty) ...[
            _buildSectionHeader('Tất cả tin nhắn', Icons.chat_rounded),
            ..._filteredContacts.asMap().entries.map(
                  (e) => _buildContactCard(e.value, e.key),
                ),
          ],
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8, top: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey.shade500),
          const SizedBox(width: 6),
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF7C3AED).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const CircularProgressIndicator(
              color: Color(0xFF7C3AED),
              strokeWidth: 3,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Đang tải cuộc trò chuyện...',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: Colors.red.shade400,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _error!,
            style: TextStyle(
              color: Colors.red.shade400,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: _loadContacts,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Thử lại'),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF7C3AED),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF7C3AED).withOpacity(0.1),
                  const Color(0xFFEC4899).withOpacity(0.1),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.chat_bubble_outline_rounded,
              size: 56,
              color: Colors.grey.shade400,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            widget.emptyMessage,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 15,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          if (_isStudent)
            ElevatedButton.icon(
              onPressed: _showTeacherList,
              icon: const Icon(Icons.school_rounded),
              label: const Text('Tìm giảng viên'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7C3AED),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildContactCard(ChatContact contact, int index, {bool isPinned = false}) {
    final hasUnread = contact.unreadCount > 0;
    final contactIsTeacher = contact.isTeacher;
    
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 300 + (index * 50)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: hasUnread
                  ? const Color(0xFF7C3AED).withOpacity(0.12)
                  : Colors.black.withOpacity(0.04),
              blurRadius: hasUnread ? 16 : 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: hasUnread
              ? Border.all(
                  color: const Color(0xFF7C3AED).withOpacity(0.2),
                  width: 1.5,
                )
              : isPinned
                  ? Border.all(
                      color: const Color(0xFFF59E0B).withOpacity(0.3),
                      width: 1.5,
                    )
                  : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => _openChat(contact),
            onLongPress: () => _showContactOptions(contact),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  _buildAvatar(contact, contactIsTeacher),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      contact.displayName,
                                      style: TextStyle(
                                        fontWeight: hasUnread
                                            ? FontWeight.w700
                                            : FontWeight.w600,
                                        fontSize: 16,
                                        color: const Color(0xFF1F2937),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (contactIsTeacher) ...[
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF10B981)
                                            .withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: const Text(
                                        'GV',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF10B981),
                                        ),
                                      ),
                                    ),
                                  ],
                                  if (isPinned) ...[
                                    const SizedBox(width: 6),
                                    const Icon(
                                      Icons.push_pin_rounded,
                                      size: 14,
                                      color: Color(0xFFF59E0B),
                                    ),
                                  ],
                                  if (contact.isMuted) ...[
                                    const SizedBox(width: 6),
                                    Icon(
                                      Icons.notifications_off_rounded,
                                      size: 14,
                                      color: Colors.grey.shade400,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            Text(
                              _formatTime(contact.lastMessageAt),
                              style: TextStyle(
                                color: hasUnread
                                    ? const Color(0xFF7C3AED)
                                    : Colors.grey.shade500,
                                fontSize: 12,
                                fontWeight: hasUnread
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            if (contact.isTyping) ...[
                              _buildTypingIndicator(),
                            ] else
                              Expanded(
                                child: Text(
                                  contact.lastMessage?.isNotEmpty == true
                                      ? contact.lastMessage!
                                      : 'Bắt đầu cuộc trò chuyện...',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: hasUnread
                                        ? const Color(0xFF374151)
                                        : Colors.grey.shade500,
                                    fontSize: 14,
                                    fontWeight: hasUnread
                                        ? FontWeight.w500
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                            if (hasUnread) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF7C3AED),
                                      Color(0xFF5B21B6),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  contact.unreadCount > 99
                                      ? '99+'
                                      : '${contact.unreadCount}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Row(
      children: [
        Text(
          'Đang nhập',
          style: TextStyle(
            color: const Color(0xFF7C3AED),
            fontSize: 14,
            fontStyle: FontStyle.italic,
          ),
        ),
        const SizedBox(width: 4),
        SizedBox(
          width: 20,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(3, (index) {
              return TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: Duration(milliseconds: 400 + (index * 150)),
                builder: (context, value, child) {
                  return Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFF7C3AED).withOpacity(value),
                      shape: BoxShape.circle,
                    ),
                  );
                },
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildAvatar(ChatContact contact, bool contactIsTeacher) {
    final avatarColors = contactIsTeacher
        ? [const Color(0xFF10B981), const Color(0xFF059669)]
        : [const Color(0xFF7C3AED), const Color(0xFF5B21B6)];

    return Stack(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: avatarColors,
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: avatarColors[0].withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: contact.photoUrl != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.network(
                    contact.photoUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _buildAvatarText(contact),
                  ),
                )
              : _buildAvatarText(contact),
        ),
        // Online indicator
        if (contact.isOnline)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: const Color(0xFF10B981),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF10B981).withOpacity(0.4),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
          ),
        // Role badge for teacher
        if (contactIsTeacher)
          Positioned(
            left: 0,
            top: 0,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: const Icon(
                Icons.school_rounded,
                size: 12,
                color: Color(0xFF10B981),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildAvatarText(ChatContact contact) {
    return Center(
      child: Text(
        contact.displayName.isNotEmpty
            ? contact.displayName[0].toUpperCase()
            : '?',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget? _buildFAB() {
    if (_isStudent) {
      return FloatingActionButton.extended(
        onPressed: _showTeacherList,
        backgroundColor: const Color(0xFF7C3AED),
        icon: const Icon(Icons.add_comment_rounded),
        label: const Text('Hỏi giảng viên'),
      );
    }
    return null;
  }

  // ==================== ACTIONS ====================

  void _openChat(ChatContact contact) async {
    HapticFeedback.lightImpact();
    await Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => ChatScreen(
          partnerId: contact.id,
          partnerName: contact.displayName,
          partnerRole: contact.role,
          partnerPhotoUrl: contact.photoUrl,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            )),
            child: child,
          );
        },
      ),
    );
    _loadContacts(silent: true);
    _loadUnreadCount();
  }

  void _showContactOptions(ChatContact contact) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: CircleAvatar(
                backgroundColor: contact.isTeacher
                    ? const Color(0xFF10B981).withOpacity(0.1)
                    : const Color(0xFF7C3AED).withOpacity(0.1),
                child: Text(
                  contact.displayName[0].toUpperCase(),
                  style: TextStyle(
                    color: contact.isTeacher
                        ? const Color(0xFF10B981)
                        : const Color(0xFF7C3AED),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              title: Text(
                contact.displayName,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                contact.isTeacher ? 'Giảng viên' : 'Học viên',
                style: TextStyle(color: Colors.grey.shade500),
              ),
            ),
            const Divider(),
            _buildOptionTile(
              icon: contact.isPinned
                  ? Icons.push_pin_outlined
                  : Icons.push_pin_rounded,
              label: contact.isPinned ? 'Bỏ ghim' : 'Ghim cuộc trò chuyện',
              color: const Color(0xFFF59E0B),
              onTap: () {
                Navigator.pop(context);
                _togglePin(contact);
              },
            ),
            _buildOptionTile(
              icon: contact.isMuted
                  ? Icons.notifications_rounded
                  : Icons.notifications_off_rounded,
              label: contact.isMuted ? 'Bật thông báo' : 'Tắt thông báo',
              color: const Color(0xFF3B82F6),
              onTap: () {
                Navigator.pop(context);
                _toggleMute(contact);
              },
            ),
            if (_isTeacher && !contact.isTeacher)
              _buildOptionTile(
                icon: Icons.history_rounded,
                label: 'Xuất lịch sử chat',
                color: const Color(0xFF10B981),
                onTap: () {
                  Navigator.pop(context);
                  _exportChatHistory(contact);
                },
              ),
            _buildOptionTile(
              icon: Icons.block_rounded,
              label: 'Chặn người dùng',
              color: Colors.red.shade400,
              onTap: () {
                Navigator.pop(context);
                _blockUser(contact);
              },
            ),
            _buildOptionTile(
              icon: Icons.delete_outline_rounded,
              label: 'Xóa cuộc trò chuyện',
              color: Colors.red.shade400,
              onTap: () {
                Navigator.pop(context);
                _deleteConversation(contact);
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionTile({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(label),
      onTap: onTap,
    );
  }

  Future<void> _togglePin(ChatContact contact) async {
    final success = await ChatService.pinConversation(
      partnerId: contact.id,
      pin: !contact.isPinned,
    );
    if (success) {
      _loadContacts(silent: true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            contact.isPinned ? 'Đã bỏ ghim' : 'Đã ghim cuộc trò chuyện',
          ),
          backgroundColor: const Color(0xFF7C3AED),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  Future<void> _toggleMute(ChatContact contact) async {
    final success = await ChatService.muteConversation(
      partnerId: contact.id,
      mute: !contact.isMuted,
    );
    if (success) {
      _loadContacts(silent: true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            contact.isMuted ? 'Đã bật thông báo' : 'Đã tắt thông báo',
          ),
          backgroundColor: const Color(0xFF7C3AED),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  Future<void> _exportChatHistory(ChatContact contact) async {
    final url = await ChatService.exportChatHistory(contact.id);
    if (url != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã xuất lịch sử chat'),
          backgroundColor: Color(0xFF10B981),
        ),
      );
    }
  }

  Future<void> _blockUser(ChatContact contact) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Chặn người dùng?'),
        content: Text(
          'Bạn sẽ không nhận được tin nhắn từ ${contact.displayName} nữa.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Chặn'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final success = await ChatService.blockUser(contact.id);
      if (success) {
        _loadContacts(silent: true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã chặn người dùng'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _deleteConversation(ChatContact contact) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa cuộc trò chuyện?'),
        content: const Text(
          'Toàn bộ tin nhắn sẽ bị xóa và không thể khôi phục.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      // For admin
      if (_isAdmin) {
        await ChatService.deleteConversation(
          user1Id: _userId,
          user2Id: contact.id,
        );
      }
      _loadContacts(silent: true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã xóa cuộc trò chuyện'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showBroadcastDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFF59E0B).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.campaign_rounded,
                color: Color(0xFFF59E0B),
              ),
            ),
            const SizedBox(width: 12),
            const Text('Gửi thông báo'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _isTeacher
                  ? 'Gửi thông báo đến tất cả học viên của bạn'
                  : 'Gửi thông báo hệ thống',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Nhập nội dung thông báo...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.trim().isEmpty) return;
              Navigator.pop(context);
              
              bool success;
              if (_isTeacher) {
                success = await ChatService.sendBroadcastMessage(
                  courseId: '', // Send to all students
                  content: controller.text.trim(),
                );
              } else {
                success = await ChatService.sendSystemNotification(
                  content: controller.text.trim(),
                );
              }
              
              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Đã gửi thông báo'),
                    backgroundColor: Color(0xFF10B981),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF7C3AED),
              foregroundColor: Colors.white,
            ),
            child: const Text('Gửi'),
          ),
        ],
      ),
    );
  }

  void _showMyStudents() async {
    final students = await ChatService.getMyStudents();
    if (!mounted) return;
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Icon(Icons.people_rounded,
                            color: Color(0xFF7C3AED)),
                        const SizedBox(width: 8),
                        Text(
                          'Học viên của tôi (${students.length})',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: students.length,
                  itemBuilder: (context, index) {
                    final student = students[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            const Color(0xFF7C3AED).withOpacity(0.1),
                        child: Text(
                          student.displayName[0].toUpperCase(),
                          style: const TextStyle(
                            color: Color(0xFF7C3AED),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(student.displayName),
                      subtitle: Text(
                        student.isOnline ? 'Đang hoạt động' : 'Offline',
                        style: TextStyle(
                          color: student.isOnline
                              ? const Color(0xFF10B981)
                              : Colors.grey,
                        ),
                      ),
                      trailing: const Icon(Icons.chat_rounded,
                          color: Color(0xFF7C3AED)),
                      onTap: () {
                        Navigator.pop(context);
                        _openChat(student);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTeacherList() async {
    final teachers = await ChatService.getMyTeachers();
    if (!mounted) return;
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Icon(Icons.school_rounded,
                            color: Color(0xFF10B981)),
                        const SizedBox(width: 8),
                        Text(
                          'Giảng viên (${teachers.length})',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: teachers.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.school_rounded,
                                size: 48, color: Colors.grey.shade300),
                            const SizedBox(height: 16),
                            Text(
                              'Bạn chưa tham gia khóa học nào',
                              style: TextStyle(color: Colors.grey.shade500),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        controller: scrollController,
                        itemCount: teachers.length,
                        itemBuilder: (context, index) {
                          final teacher = teachers[index];
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor:
                                  const Color(0xFF10B981).withOpacity(0.1),
                              child: Text(
                                teacher.displayName[0].toUpperCase(),
                                style: const TextStyle(
                                  color: Color(0xFF10B981),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            title: Text(teacher.displayName),
                            subtitle: Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: teacher.isOnline
                                        ? const Color(0xFF10B981)
                                        : Colors.grey,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  teacher.isOnline
                                      ? 'Đang hoạt động'
                                      : 'Offline',
                                  style: TextStyle(
                                    color: teacher.isOnline
                                        ? const Color(0xFF10B981)
                                        : Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                            trailing: const Icon(Icons.chat_rounded,
                                color: Color(0xFF10B981)),
                            onTap: () {
                              Navigator.pop(context);
                              _openChat(teacher);
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showStatistics() async {
    final stats = await ChatService.getChatStatistics();
    if (!mounted) return;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF7C3AED).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.bar_chart_rounded,
                color: Color(0xFF7C3AED),
              ),
            ),
            const SizedBox(width: 12),
            const Text('Thống kê chat'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildStatRow('Tổng tin nhắn', '${stats['totalMessages'] ?? 0}'),
            _buildStatRow('Học viên đã chat', '${stats['studentsChatted'] ?? 0}'),
            _buildStatRow('Tin nhắn hôm nay', '${stats['todayMessages'] ?? 0}'),
            _buildStatRow(
                'Thời gian phản hồi TB', '${stats['avgResponseTime'] ?? 0} phút'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600)),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF7C3AED),
            ),
          ),
        ],
      ),
    );
  }

  void _showChatSettings() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Icon(Icons.settings_rounded, color: Color(0xFF7C3AED)),
                  SizedBox(width: 8),
                  Text(
                    'Cài đặt chat',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildOptionTile(
              icon: Icons.block_rounded,
              label: 'Danh sách chặn',
              color: Colors.red.shade400,
              onTap: () {
                Navigator.pop(context);
                _showBlockedUsers();
              },
            ),
            _buildOptionTile(
              icon: Icons.notifications_rounded,
              label: 'Cài đặt thông báo',
              color: const Color(0xFF3B82F6),
              onTap: () => Navigator.pop(context),
            ),
            _buildOptionTile(
              icon: Icons.privacy_tip_rounded,
              label: 'Quyền riêng tư',
              color: const Color(0xFF10B981),
              onTap: () => Navigator.pop(context),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showBlockedUsers() async {
    final blocked = await ChatService.getBlockedUsers();
    if (!mounted) return;
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(Icons.block_rounded, color: Colors.red.shade400),
                      const SizedBox(width: 8),
                      Text(
                        'Danh sách chặn (${blocked.length})',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (blocked.isEmpty)
              Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  'Chưa chặn ai',
                  style: TextStyle(color: Colors.grey.shade500),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                itemCount: blocked.length,
                itemBuilder: (context, index) {
                  final user = blocked[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.grey.shade200,
                      child: Text(user.displayName[0].toUpperCase()),
                    ),
                    title: Text(user.displayName),
                    trailing: TextButton(
                      onPressed: () async {
                        await ChatService.unblockUser(user.id);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Đã bỏ chặn'),
                            backgroundColor: Color(0xFF10B981),
                          ),
                        );
                      },
                      child: const Text('Bỏ chặn'),
                    ),
                  );
                },
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime? time) {
    if (time == null) return '';
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inMinutes < 1) {
      return 'Vừa xong';
    } else if (diff.inHours < 1) {
      return '${diff.inMinutes}p trước';
    } else if (now.year == time.year &&
        now.month == time.month &&
        now.day == time.day) {
      return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    } else if (diff.inDays < 7) {
      final weekdays = ['CN', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7'];
      return weekdays[time.weekday % 7];
    }
    return '${time.day.toString().padLeft(2, '0')}/${time.month.toString().padLeft(2, '0')}';
  }
}
