import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/user.dart';

class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  final _db = DatabaseHelper();
  List<User> _users = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers(); // Load users when screen opens.
  }

  // Concept: READ operation - Fetches all users from DB.
  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    List<User> users = await _db.getAllUsers();
    if (!mounted) return;
    setState(() {
      _users = users;
      _isLoading = false;
    });
  }

  // Concept: DELETE operation - Removes a user after confirmation.
  Future<void> _deleteUser(User user) async {
    // Show confirmation dialog.
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete User'),
        content: Text('Are you sure you want to delete "${user.name}"? Their tasks will also be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _db.deleteUser(user.id!);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User deleted successfully!')),
      );
      _loadUsers(); // Refresh the list.
    }
  }

  // Concept: UPDATE operation - Shows a dialog to edit Name/Password.
  Future<void> _editUser(User user) async {
    // Controllers pre-filled with existing data.
    TextEditingController nameController = TextEditingController(text: user.name);
    TextEditingController passController = TextEditingController(text: user.password);

    bool? saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit User'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Full Name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: passController,
              decoration: const InputDecoration(labelText: 'New Password'),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (saved == true) {
      // Update the user object with new values.
      User updatedUser = User(
        id: user.id,
        name: nameController.text.trim(),
        email: user.email, // Email is kept as-is (primary key constraint).
        password: passController.text.trim(),
      );
      await _db.updateUser(updatedUser);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User updated successfully!')),
      );
      _loadUsers(); // Refresh the list.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registered Users'),
        backgroundColor: Colors.teal,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _users.isEmpty
          ? const Center(child: Text('No users registered yet.'))
          : ListView.builder( // CONCEPT: Scrollable list (ListView.builder)
        itemCount: _users.length,
        itemBuilder: (context, index) {
          User user = _users[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            elevation: 2,
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.teal.shade100,
                child: Text(
                  user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              title: Text(user.name),
              subtitle: Text(user.email),
              // CONCEPT: Trailing Row with Edit & Delete buttons (CRUD Actions).
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // UPDATE Button
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () => _editUser(user),
                    tooltip: 'Edit User',
                  ),
                  // DELETE Button
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _deleteUser(user),
                    tooltip: 'Delete User',
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}