import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../models/chat_message.dart';
import '../../services/auth_service.dart';
import '../../services/chat_service.dart';

/// Màn hình chat chi tiết với đầy đủ chức năng
class ChatScreen extends StatefulWidget {
  final String partnerId;
  final String partnerName;
  final String? partnerRole;
  final String? partnerPhotoUrl;

  const ChatScreen({
    super.key,
    required this.partnerId,
    required this.partnerName,
    this.partnerRole,
    this.partnerPhotoUrl,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with TickerProviderStateMixin {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  final List<ChatMessage> _messages = [];
  Timer? _pollingTimer;
  Timer? _typingTimer;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _isSending = false;
  bool _isTyping = false;
  bool _partnerIsTyping = false;
  String? _error;
  bool _showScrollToBottom = false;
  bool _hasMoreMessages = true;

  // Reply state
  ChatMessage? _replyingTo;

  // User info
  late String _userId;
  late String _userRole;
  late String _userName;

  late AnimationController _sendButtonController;
  late Animation<double> _sendButtonAnimation;

  // Available reactions
  final List<String> _reactions = ['❤️', '👍', '😂', '😮', '😢', '😡'];

  @override
  void initState() {
    super.initState();
    final authService = context.read<AuthService>();
    _userId = authService.userId;
    _userRole = authService.currentUserRole ?? 'student';
    _userName = authService.currentUserName ?? 'User';

    _sendButtonController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _sendButtonAnimation = CurvedAnimation(
      parent: _sendButtonController,
      curve: Curves.easeOut,
    );

    _messageController.addListener(_onTextChanged);
    _scrollController.addListener(_onScroll);

    _loadMessages();
    _pollingTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => _loadMessages(silent: true),
    );

    // Update online status
    ChatService.updateOnlineStatus(true);
  }

  void _onTextChanged() {
    final hasText = _messageController.text.trim().isNotEmpty;
    if (hasText) {
      _sendButtonController.forward();
      _sendTypingStatus(true);
    } else {
      _sendButtonController.reverse();
      _sendTypingStatus(false);
    }
  }

  void _sendTypingStatus(bool isTyping) {
    if (_isTyping == isTyping) return;
    _isTyping = isTyping;

    _typingTimer?.cancel();
    ChatService.sendTypingStatus(
      partnerId: widget.partnerId,
      isTyping: isTyping,
    );

    if (isTyping) {
      // Auto stop typing after 3 seconds of no input
      _typingTimer = Timer(const Duration(seconds: 3), () {
        _sendTypingStatus(false);
      });
    }
  }

  void _onScroll() {
    // Show/hide scroll to bottom button
    final showButton = _scrollController.offset > 200;
    if (showButton != _showScrollToBottom) {
      setState(() => _showScrollToBottom = showButton);
    }

    // Load more messages when reaching top
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 100 &&
        !_isLoadingMore &&
        _hasMoreMessages) {
      _loadMoreMessages();
    }
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _typingTimer?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    _sendButtonController.dispose();
    _sendTypingStatus(false);
    super.dispose();
  }

  Future<void> _loadMessages({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final messages = await ChatService.getMessages(widget.partnerId);
      if (!mounted) return;
      setState(() {
        _messages
          ..clear()
          ..addAll(messages);
        _isLoading = false;
        _hasMoreMessages = messages.length >= 50;
      });
      await ChatService.markRead(widget.partnerId);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Không thể tải tin nhắn';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMoreMessages() async {
    if (_messages.isEmpty || _isLoadingMore) return;

    setState(() => _isLoadingMore = true);

    try {
      final oldestMessage = _messages.first;
      final moreMessages = await ChatService.getMessages(
        widget.partnerId,
        before: oldestMessage.createdAt,
      );

      if (!mounted) return;
      setState(() {
        _messages.insertAll(0, moreMessages);
        _hasMoreMessages = moreMessages.length >= 50;
        _isLoadingMore = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoadingMore = false);
    }
  }

  Future<void> _sendMessage() async {
    final content = _messageController.text.trim();
    if (content.isEmpty || _isSending) return;

    setState(() => _isSending = true);
    HapticFeedback.lightImpact();

    // Create optimistic message
    final tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
    final optimisticMessage = ChatMessage.optimistic(
      tempId: tempId,
      senderId: _userId,
      receiverId: widget.partnerId,
      content: content,
      replyToId: _replyingTo?.id,
      replyToContent: _replyingTo?.content,
      replyToSenderId: _replyingTo?.senderId,
    );

    setState(() {
      _messages.add(optimisticMessage);
      _replyingTo = null;
    });
    _messageController.clear();
    _scrollToBottom();

    // Send to server
    final sent = await ChatService.sendMessage(
      receiverId: widget.partnerId,
      content: content,
      replyToId: optimisticMessage.replyToId,
    );

    if (!mounted) return;

    setState(() {
      // Replace optimistic message with real one
      final index = _messages.indexWhere((m) => m.id == tempId);
      if (index != -1) {
        if (sent != null) {
          _messages[index] = sent;
        } else {
          // Mark as failed
          _messages[index] = optimisticMessage.copyWith(
            status: MessageStatus.failed,
          );
        }
      }
      _isSending = false;
    });

    if (sent == null) {
      _showErrorSnackbar('Không thể gửi tin nhắn');
    }
  }

  Future<void> _sendImageMessage() async {
    // TODO: Implement image picker
    _showInfoSnackbar('Tính năng đang phát triển');
  }

  Future<void> _sendAudioMessage() async {
    // TODO: Implement audio recorder
    _showInfoSnackbar('Tính năng đang phát triển');
  }

  Future<void> _sendFileMessage() async {
    // TODO: Implement file picker
    _showInfoSnackbar('Tính năng đang phát triển');
  }

  Future<void> _editMessage(ChatMessage message) async {
    final controller = TextEditingController(text: message.content);
    final newContent = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Chỉnh sửa tin nhắn'),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF7C3AED),
            ),
            child: const Text('Lưu'),
          ),
        ],
      ),
    );

    if (newContent != null && newContent.isNotEmpty && newContent != message.content) {
      final success = await ChatService.editMessage(
        messageId: message.id,
        newContent: newContent,
      );
      if (success) {
        _loadMessages(silent: true);
        _showSuccessSnackbar('Đã chỉnh sửa tin nhắn');
      }
    }
  }

  Future<void> _deleteMessage(ChatMessage message) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa tin nhắn?'),
        content: const Text('Tin nhắn sẽ bị xóa và không thể khôi phục.'),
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
      final success = await ChatService.deleteMessage(message.id);
      if (success) {
        setState(() {
          _messages.removeWhere((m) => m.id == message.id);
        });
        _showSuccessSnackbar('Đã xóa tin nhắn');
      }
    }
  }

  Future<void> _addReaction(ChatMessage message, String emoji) async {
    HapticFeedback.lightImpact();
    final success = await ChatService.addReaction(
      messageId: message.id,
      emoji: emoji,
    );
    if (success) {
      _loadMessages(silent: true);
    }
  }

  void _replyTo(ChatMessage message) {
    setState(() => _replyingTo = message);
    _focusNode.requestFocus();
  }

  void _cancelReply() {
    setState(() => _replyingTo = null);
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(message),
          ],
        ),
        backgroundColor: Colors.red.shade400,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showSuccessSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(message),
          ],
        ),
        backgroundColor: const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showInfoSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.info_outline, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(message),
          ],
        ),
        backgroundColor: const Color(0xFF3B82F6),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reversedMessages = _messages.reversed.toList();
    final partnerIsTeacher = widget.partnerRole == 'teacher';

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: _buildAppBar(partnerIsTeacher),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: _buildMessageList(reversedMessages),
              ),
              if (_partnerIsTyping) _buildTypingIndicator(),
              if (_replyingTo != null) _buildReplyPreview(),
              _buildInputArea(),
            ],
          ),
          if (_showScrollToBottom)
            Positioned(
              right: 16,
              bottom: 90,
              child: _buildScrollToBottomButton(),
            ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(bool partnerIsTeacher) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 18,
            color: Color(0xFF374151),
          ),
        ),
        onPressed: () => Navigator.pop(context),
      ),
      titleSpacing: 0,
      title: GestureDetector(
        onTap: () => _showPartnerProfile(),
        child: Row(
          children: [
            _buildPartnerAvatar(partnerIsTeacher),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          widget.partnerName,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1F2937),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (partnerIsTeacher) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981).withOpacity(0.1),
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
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFF10B981),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _partnerIsTyping
                            ? 'Đang nhập...'
                            : (partnerIsTeacher ? 'Giảng viên' : 'Học viên'),
                        style: TextStyle(
                          fontSize: 12,
                          color: _partnerIsTyping
                              ? const Color(0xFF7C3AED)
                              : Colors.grey.shade500,
                          fontStyle: _partnerIsTyping
                              ? FontStyle.italic
                              : FontStyle.normal,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        Container(
          margin: const EdgeInsets.only(right: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(
              Icons.call_rounded,
              color: Color(0xFF10B981),
            ),
            onPressed: () => _showInfoSnackbar('Tính năng đang phát triển'),
          ),
        ),
        Container(
          margin: const EdgeInsets.only(right: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(
              Icons.more_vert_rounded,
              color: Color(0xFF374151),
            ),
            onPressed: () => _showChatOptions(),
          ),
        ),
      ],
    );
  }

  Widget _buildPartnerAvatar(bool partnerIsTeacher) {
    final avatarColors = partnerIsTeacher
        ? [const Color(0xFF10B981), const Color(0xFF059669)]
        : [const Color(0xFF7C3AED), const Color(0xFF5B21B6)];

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: avatarColors,
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: avatarColors[0].withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: widget.partnerPhotoUrl != null
          ? ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.network(
                widget.partnerPhotoUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _buildAvatarText(),
              ),
            )
          : _buildAvatarText(),
    );
  }

  Widget _buildAvatarText() {
    return Center(
      child: Text(
        widget.partnerName.isNotEmpty
            ? widget.partnerName[0].toUpperCase()
            : '?',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildMessageList(List<ChatMessage> messages) {
    if (_isLoading && _messages.isEmpty) {
      return _buildLoadingState();
    }

    if (_error != null && _messages.isEmpty) {
      return _buildErrorState();
    }

    if (messages.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      controller: _scrollController,
      reverse: true,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      itemCount: messages.length + (_isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (_isLoadingMore && index == messages.length) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(
                color: Color(0xFF7C3AED),
                strokeWidth: 2,
              ),
            ),
          );
        }

        final message = messages[index];
        final isMine = message.isMine(_userId);

        // Check if we should show date separator
        final showDateSeparator = index == messages.length - 1 ||
            !_isSameDay(message.createdAt, messages[index + 1].createdAt);

        // Check if messages are from same sender (for grouping)
        final isFirstInGroup = index == messages.length - 1 ||
            messages[index + 1].senderId != message.senderId ||
            message.createdAt.difference(messages[index + 1].createdAt).inMinutes > 5;

        final isLastInGroup = index == 0 ||
            messages[index - 1].senderId != message.senderId ||
            messages[index - 1].createdAt.difference(message.createdAt).inMinutes > 5;

        return Column(
          children: [
            if (showDateSeparator) _buildDateSeparator(message.createdAt),
            _buildMessageBubble(
              message,
              isMine,
              isFirstInGroup: isFirstInGroup,
              isLastInGroup: isLastInGroup,
            ),
          ],
        );
      },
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
            'Đang tải tin nhắn...',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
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
            onPressed: _loadMessages,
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
            padding: const EdgeInsets.all(32),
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
              Icons.waving_hand_rounded,
              size: 56,
              color: const Color(0xFF7C3AED).withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Bắt đầu cuộc trò chuyện!',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF374151),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Gửi tin nhắn đầu tiên để bắt đầu',
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Widget _buildDateSeparator(DateTime date) {
    final now = DateTime.now();
    String dateText;

    if (_isSameDay(date, now)) {
      dateText = 'Hôm nay';
    } else if (_isSameDay(date, now.subtract(const Duration(days: 1)))) {
      dateText = 'Hôm qua';
    } else {
      dateText =
          '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          Expanded(child: Divider(color: Colors.grey.shade300)),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Text(
              dateText,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(child: Divider(color: Colors.grey.shade300)),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(
    ChatMessage message,
    bool isMine, {
    required bool isFirstInGroup,
    required bool isLastInGroup,
  }) {
    final alignment = isMine ? Alignment.centerRight : Alignment.centerLeft;

    // Handle deleted message
    if (message.isDeleted) {
      return Align(
        alignment: alignment,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            'Tin nhắn đã bị xóa',
            style: TextStyle(
              color: Colors.grey.shade500,
              fontStyle: FontStyle.italic,
              fontSize: 14,
            ),
          ),
        ),
      );
    }

    // Handle system message
    if (message.isSystemMessage) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFF3B82F6).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.info_outline_rounded,
                size: 14,
                color: Color(0xFF3B82F6),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                message.content,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 13,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      );
    }

    // Handle broadcast message
    if (message.isBroadcast) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFFF59E0B).withOpacity(0.1),
              const Color(0xFFF59E0B).withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFF59E0B).withOpacity(0.3),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.campaign_rounded,
                    size: 16,
                    color: Color(0xFFF59E0B),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Thông báo từ ${message.senderName ?? 'Giảng viên'}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFF59E0B),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              message.content,
              style: const TextStyle(
                color: Color(0xFF374151),
                fontSize: 14,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _formatTime(message.createdAt),
              style: TextStyle(
                color: Colors.grey.shade500,
                fontSize: 11,
              ),
            ),
          ],
        ),
      );
    }

    final bubbleDecoration = isMine
        ? BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF7C3AED), Color(0xFF5B21B6)],
            ),
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(20),
              topRight: Radius.circular(isFirstInGroup ? 20 : 6),
              bottomLeft: const Radius.circular(20),
              bottomRight: Radius.circular(isLastInGroup ? 20 : 6),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF7C3AED).withOpacity(0.25),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          )
        : BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(isFirstInGroup ? 20 : 6),
              topRight: const Radius.circular(20),
              bottomLeft: Radius.circular(isLastInGroup ? 20 : 6),
              bottomRight: const Radius.circular(20),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          );

    final textColor = isMine ? Colors.white : const Color(0xFF1F2937);

    return Align(
      alignment: alignment,
      child: GestureDetector(
        onLongPress: () => _showMessageOptions(message, isMine),
        onDoubleTap: () => _showReactionPicker(message),
        child: Container(
          margin: EdgeInsets.only(
            top: isFirstInGroup ? 8 : 2,
            bottom: 2,
            left: isMine ? 60 : 0,
            right: isMine ? 0 : 60,
          ),
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75,
          ),
          child: Column(
            crossAxisAlignment:
                isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              // Reply preview
              if (message.replyToId != null) _buildReplyPreviewInBubble(message, isMine),
              
              // Message content
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: bubbleDecoration,
                child: Column(
                  crossAxisAlignment:
                      isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    // Media content
                    if (message.isMediaMessage) _buildMediaContent(message, isMine),
                    
                    // Text content
                    if (message.content.isNotEmpty && message.type == MessageType.text)
                      Text(
                        message.content,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 15,
                          height: 1.4,
                        ),
                      ),
                    
                    const SizedBox(height: 4),
                    
                    // Time and status
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (message.isEdited) ...[
                          Text(
                            'đã chỉnh sửa',
                            style: TextStyle(
                              color: isMine
                                  ? Colors.white.withOpacity(0.6)
                                  : Colors.grey.shade400,
                              fontSize: 10,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                          const SizedBox(width: 4),
                        ],
                        Text(
                          _formatTime(message.createdAt),
                          style: TextStyle(
                            color: isMine
                                ? Colors.white.withOpacity(0.7)
                                : Colors.grey.shade500,
                            fontSize: 11,
                          ),
                        ),
                        if (isMine) ...[
                          const SizedBox(width: 4),
                          _buildMessageStatus(message),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              
              // Reactions
              if (message.reactionCounts != null && message.reactionCounts!.isNotEmpty)
                _buildReactions(message),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReplyPreviewInBubble(ChatMessage message, bool isMine) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isMine
            ? Colors.white.withOpacity(0.1)
            : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border(
          left: BorderSide(
            color: isMine ? Colors.white54 : const Color(0xFF7C3AED),
            width: 3,
          ),
        ),
      ),
      child: Text(
        message.replyToContent ?? '',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: isMine ? Colors.white70 : Colors.grey.shade600,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildMediaContent(ChatMessage message, bool isMine) {
    switch (message.type) {
      case MessageType.image:
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          constraints: const BoxConstraints(maxHeight: 200),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: message.mediaUrl != null
                ? Image.network(
                    message.mediaUrl!,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return Container(
                        width: 150,
                        height: 150,
                        color: Colors.grey.shade200,
                        child: const Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        ),
                      );
                    },
                  )
                : Container(
                    width: 150,
                    height: 150,
                    color: Colors.grey.shade200,
                    child: const Icon(Icons.image_rounded),
                  ),
          ),
        );

      case MessageType.audio:
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isMine
                ? Colors.white.withOpacity(0.1)
                : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.play_circle_filled_rounded,
                color: isMine ? Colors.white : const Color(0xFF7C3AED),
                size: 36,
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tin nhắn thoại',
                    style: TextStyle(
                      color: isMine ? Colors.white : const Color(0xFF374151),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    message.audioDurationFormatted,
                    style: TextStyle(
                      color: isMine ? Colors.white70 : Colors.grey.shade500,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );

      case MessageType.file:
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isMine
                ? Colors.white.withOpacity(0.1)
                : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isMine
                      ? Colors.white.withOpacity(0.2)
                      : const Color(0xFF7C3AED).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.insert_drive_file_rounded,
                  color: isMine ? Colors.white : const Color(0xFF7C3AED),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      message.fileName ?? 'Tệp đính kèm',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isMine ? Colors.white : const Color(0xFF374151),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      message.fileSizeFormatted,
                      style: TextStyle(
                        color: isMine ? Colors.white70 : Colors.grey.shade500,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );

      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildMessageStatus(ChatMessage message) {
    IconData icon;
    Color color;

    switch (message.status) {
      case MessageStatus.sending:
        icon = Icons.access_time_rounded;
        color = Colors.white.withOpacity(0.5);
        break;
      case MessageStatus.sent:
        icon = Icons.done_rounded;
        color = Colors.white.withOpacity(0.7);
        break;
      case MessageStatus.delivered:
        icon = Icons.done_all_rounded;
        color = Colors.white.withOpacity(0.7);
        break;
      case MessageStatus.read:
        icon = Icons.done_all_rounded;
        color = Colors.white;
        break;
      case MessageStatus.failed:
        icon = Icons.error_outline_rounded;
        color = Colors.red.shade300;
        break;
    }

    return Icon(icon, size: 14, color: color);
  }

  Widget _buildReactions(ChatMessage message) {
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: message.reactionCounts!.entries.map((entry) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Text(
              '${entry.key} ${entry.value}',
              style: const TextStyle(fontSize: 12),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          Text(
            '${widget.partnerName} đang nhập',
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 13,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 24,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(3, (index) {
                return TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: Duration(milliseconds: 400 + (index * 150)),
                  builder: (context, value, child) {
                    return Container(
                      width: 5,
                      height: 5,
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
      ),
    );
  }

  Widget _buildReplyPreview() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.grey.shade200),
          left: const BorderSide(color: Color(0xFF7C3AED), width: 4),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Đang trả lời ${_replyingTo!.senderId == _userId ? 'chính mình' : widget.partnerName}',
                  style: const TextStyle(
                    color: Color(0xFF7C3AED),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _replyingTo!.content,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.close_rounded, color: Colors.grey.shade400),
            onPressed: _cancelReply,
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(14),
              ),
              child: IconButton(
                icon: const Icon(
                  Icons.add_rounded,
                  color: Color(0xFF6B7280),
                ),
                onPressed: _showAttachmentOptions,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: TextField(
                  controller: _messageController,
                  focusNode: _focusNode,
                  minLines: 1,
                  maxLines: 5,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: 'Nhập tin nhắn...',
                    hintStyle: TextStyle(
                      color: Colors.grey.shade400,
                      fontSize: 15,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                  ),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
            ),
            const SizedBox(width: 10),
            AnimatedBuilder(
              animation: _sendButtonAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: 0.8 + (_sendButtonAnimation.value * 0.2),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: _messageController.text.trim().isNotEmpty
                          ? const LinearGradient(
                              colors: [Color(0xFF7C3AED), Color(0xFF5B21B6)],
                            )
                          : null,
                      color: _messageController.text.trim().isEmpty
                          ? const Color(0xFFF3F4F6)
                          : null,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: _messageController.text.trim().isNotEmpty
                          ? [
                              BoxShadow(
                                color: const Color(0xFF7C3AED).withOpacity(0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : null,
                    ),
                    child: IconButton(
                      icon: _isSending
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Icon(
                              Icons.send_rounded,
                              color: _messageController.text.trim().isNotEmpty
                                  ? Colors.white
                                  : Colors.grey.shade400,
                            ),
                      onPressed: _isSending ? null : _sendMessage,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScrollToBottomButton() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 200),
      builder: (context, value, child) {
        return Transform.scale(scale: value, child: child);
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: IconButton(
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: Color(0xFF7C3AED),
          ),
          onPressed: _scrollToBottom,
        ),
      ),
    );
  }

  // ==================== DIALOGS ====================

  void _showPartnerProfile() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(24),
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
            const SizedBox(height: 24),
            _buildPartnerAvatar(widget.partnerRole == 'teacher'),
            const SizedBox(height: 16),
            Text(
              widget.partnerName,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.partnerRole == 'teacher' ? 'Giảng viên' : 'Học viên',
              style: TextStyle(
                color: Colors.grey.shade500,
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _showChatOptions() {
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
            const SizedBox(height: 20),
            _buildOptionTile(
              icon: Icons.search_rounded,
              label: 'Tìm kiếm trong cuộc trò chuyện',
              color: const Color(0xFF7C3AED),
              onTap: () {
                Navigator.pop(context);
                _showInfoSnackbar('Tính năng đang phát triển');
              },
            ),
            _buildOptionTile(
              icon: Icons.notifications_off_rounded,
              label: 'Tắt thông báo',
              color: const Color(0xFF3B82F6),
              onTap: () {
                Navigator.pop(context);
                _showInfoSnackbar('Tính năng đang phát triển');
              },
            ),
            if (_userRole == 'teacher')
              _buildOptionTile(
                icon: Icons.history_rounded,
                label: 'Xuất lịch sử chat',
                color: const Color(0xFF10B981),
                onTap: () async {
                  Navigator.pop(context);
                  await ChatService.exportChatHistory(widget.partnerId);
                  _showSuccessSnackbar('Đã xuất lịch sử chat');
                },
              ),
            _buildOptionTile(
              icon: Icons.block_rounded,
              label: 'Chặn người dùng',
              color: Colors.orange,
              onTap: () async {
                Navigator.pop(context);
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Chặn người dùng?'),
                    content: Text(
                      'Bạn sẽ không nhận được tin nhắn từ ${widget.partnerName} nữa.',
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
                  await ChatService.blockUser(widget.partnerId);
                  Navigator.pop(context);
                }
              },
            ),
            _buildOptionTile(
              icon: Icons.delete_outline_rounded,
              label: 'Xóa cuộc trò chuyện',
              color: Colors.red.shade400,
              onTap: () => Navigator.pop(context),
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

  void _showMessageOptions(ChatMessage message, bool isMine) {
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
            const SizedBox(height: 20),
            _buildOptionTile(
              icon: Icons.reply_rounded,
              label: 'Trả lời',
              color: const Color(0xFF10B981),
              onTap: () {
                Navigator.pop(context);
                _replyTo(message);
              },
            ),
            _buildOptionTile(
              icon: Icons.copy_rounded,
              label: 'Sao chép',
              color: const Color(0xFF7C3AED),
              onTap: () {
                Clipboard.setData(ClipboardData(text: message.content));
                Navigator.pop(context);
                _showSuccessSnackbar('Đã sao chép tin nhắn');
              },
            ),
            _buildOptionTile(
              icon: Icons.emoji_emotions_outlined,
              label: 'Thêm biểu cảm',
              color: const Color(0xFFF59E0B),
              onTap: () {
                Navigator.pop(context);
                _showReactionPicker(message);
              },
            ),
            if (isMine) ...[
              _buildOptionTile(
                icon: Icons.edit_rounded,
                label: 'Chỉnh sửa',
                color: const Color(0xFF3B82F6),
                onTap: () {
                  Navigator.pop(context);
                  _editMessage(message);
                },
              ),
              _buildOptionTile(
                icon: Icons.delete_outline_rounded,
                label: 'Xóa tin nhắn',
                color: Colors.red.shade400,
                onTap: () {
                  Navigator.pop(context);
                  _deleteMessage(message);
                },
              ),
            ],
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showReactionPicker(ChatMessage message) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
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
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _reactions.map((emoji) {
                return GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                    _addReaction(message, emoji);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      emoji,
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showAttachmentOptions() {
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
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildAttachmentOption(
                  icon: Icons.image_rounded,
                  label: 'Hình ảnh',
                  color: const Color(0xFF7C3AED),
                  onTap: () {
                    Navigator.pop(context);
                    _sendImageMessage();
                  },
                ),
                _buildAttachmentOption(
                  icon: Icons.camera_alt_rounded,
                  label: 'Camera',
                  color: const Color(0xFF10B981),
                  onTap: () {
                    Navigator.pop(context);
                    _showInfoSnackbar('Tính năng đang phát triển');
                  },
                ),
                _buildAttachmentOption(
                  icon: Icons.mic_rounded,
                  label: 'Ghi âm',
                  color: const Color(0xFFF59E0B),
                  onTap: () {
                    Navigator.pop(context);
                    _sendAudioMessage();
                  },
                ),
                _buildAttachmentOption(
                  icon: Icons.insert_drive_file_rounded,
                  label: 'Tệp',
                  color: const Color(0xFF3B82F6),
                  onTap: () {
                    Navigator.pop(context);
                    _sendFileMessage();
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildAttachmentOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
