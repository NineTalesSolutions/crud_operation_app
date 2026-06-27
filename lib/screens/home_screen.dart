import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/task.dart';
import 'add_edit_task_screen.dart';
// 🆕 Import for the User List Screen
import 'user_list_screen.dart';

class HomeScreen extends StatefulWidget {
  final int userId; // Concept: Received from SignIn Screen.
  const HomeScreen({super.key, required this.userId});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _db = DatabaseHelper();
  List<Task> _tasks = []; // Concept: List to hold tasks for UI.
  bool _isLoading = true;

  // Concept: initState() - Called once when the screen is built.
  @override
  void initState() {
    super.initState();
    _loadTasks(); // Load tasks immediately.
  }

  // Concept: READ operation (Fetch all tasks for this user).
  Future<void> _loadTasks() async {
    setState(() => _isLoading = true);
    List<Task> tasks = await _db.getTasksByUser(widget.userId);
    // ✅ FIX: Check if mounted before updating UI
    if (!mounted) return;
    setState(() {
      _tasks = tasks; // Update the list.
      _isLoading = false;
    });
  }

  // Concept: DELETE operation.
  Future<void> _deleteTask(int id) async {
    await _db.deleteTask(id);
    // ✅ FIX: Check if mounted before showing SnackBar
    if (!mounted) return;
    _loadTasks(); // Concept: Refresh the list after deletion.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Task deleted!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
        actions: [
          // 🆕 NEW BUTTON: Navigate to User List Screen (READ All Users).
          IconButton(
            icon: const Icon(Icons.people),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const UserListScreen()),
              );
            },
            tooltip: 'View All Users',
          ),
          // Logout Button.
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pushReplacementNamed(context, '/'), // Go to login.
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _tasks.isEmpty // Concept: Ternary operator for empty state.
          ? const Center(child: Text('No tasks. Add one!'))
          : ListView.builder(
        itemCount: _tasks.length,
        itemBuilder: (context, index) {
          Task task = _tasks[index];
          return Card(
            child: ListTile(
              title: Text(task.title),
              subtitle: Text(task.description ?? ''), // Null-aware operator.
              trailing: Text(task.dateTime),
              // Concept: OnTap -> Navigate to Edit Screen (UPDATE).
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddEditTaskScreen(
                      userId: widget.userId,
                      existingTask: task, // Passing the task to edit.
                    ),
                  ),
                );
                _loadTasks(); // Refresh after edit.
              },
              // Concept: OnLongPress -> DELETE.
              onLongPress: () => _deleteTask(task.id!),
            ),
          );
        },
      ),
      // Concept: FloatingActionButton to trigger CREATE operation.
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddEditTaskScreen(userId: widget.userId),
            ),
          );
          _loadTasks(); // Refresh after adding.
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}