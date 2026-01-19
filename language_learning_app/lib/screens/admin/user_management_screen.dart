import 'package:flutter/material.dart';
import '../../services/admin_service.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  bool _isLoading = false;
  List<Map<String, dynamic>> _users = [];

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    final users = await AdminService.getUsers();
    if (mounted) {
      setState(() {
        _users = users;
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleLock(Map<String, dynamic> user) async {
    final isLocked = user['isLocked'] == true;
    final success = await AdminService.updateUser(
      user['id'] as String,
      isLocked: !isLocked,
    );
    if (success) {
      await _loadUsers();
    }
  }

  Future<void> _updateRole(Map<String, dynamic> user, String role) async {
    final success = await AdminService.updateUser(
      user['id'] as String,
      role: role,
    );
    if (success) {
      await _loadUsers();
    }
  }

  Future<void> _deleteUser(Map<String, dynamic> user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Xóa tài khoản "${user['email']}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await AdminService.deleteUser(user['id'] as String);
      if (success) {
        await _loadUsers();
      }
    }
  }

  Future<void> _showAddUserDialog() async {
    final emailController = TextEditingController();
    final nameController = TextEditingController();
    final passwordController = TextEditingController();
    String role = 'student';

    final created = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tạo người dùng'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Họ và tên',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Mật khẩu',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: role,
                decoration: const InputDecoration(
                  labelText: 'Vai trò',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'student', child: Text('Học viên')),
                  DropdownMenuItem(value: 'teacher', child: Text('Giáo viên')),
                  DropdownMenuItem(value: 'admin', child: Text('Quản trị')),
                ],
                onChanged: (value) {
                  role = value ?? 'student';
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () async {
              final success = await AdminService.createUser(
                email: emailController.text.trim(),
                password: passwordController.text,
                displayName: nameController.text.trim(),
                role: role,
              );
              if (context.mounted) {
                Navigator.pop(context, success);
              }
            },
            child: const Text('Tạo'),
          ),
        ],
      ),
    );

    if (created == true) {
      await _loadUsers();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý người dùng'),
        actions: [
          IconButton(
            onPressed: _showAddUserDialog,
            icon: const Icon(Icons.person_add),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadUsers,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _users.length,
                itemBuilder: (context, index) {
                  final user = _users[index];
                  final isLocked = user['isLocked'] == true;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      title: Text(user['displayName'] ?? 'User'),
                      subtitle: Text(user['email'] ?? ''),
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) async {
                          switch (value) {
                            case 'lock':
                            case 'unlock':
                              await _toggleLock(user);
                              break;
                            case 'delete':
                              await _deleteUser(user);
                              break;
                            default:
                              await _updateRole(user, value);
                          }
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: isLocked ? 'unlock' : 'lock',
                            child: Text(isLocked ? 'Mở khóa' : 'Khóa'),
                          ),
                          const PopupMenuItem(
                            value: 'student',
                            child: Text('Đặt vai trò: Học viên'),
                          ),
                          const PopupMenuItem(
                            value: 'teacher',
                            child: Text('Đặt vai trò: Giáo viên'),
                          ),
                          const PopupMenuItem(
                            value: 'admin',
                            child: Text('Đặt vai trò: Quản trị'),
                          ),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Text(
                              'Xóa',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
