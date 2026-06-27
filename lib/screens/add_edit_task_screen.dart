import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/task.dart';


class AddEditTaskScreen extends StatefulWidget {
  final int userId;
  final Task? existingTask; // If null -> Add mode. If not null -> Edit mode.
  const AddEditTaskScreen({super.key, required this.userId, this.existingTask});

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _db = DatabaseHelper();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Concept: If editing, pre-fill the controllers with existing data.
    if (widget.existingTask != null) {
      _titleController.text = widget.existingTask!.title;
      _descController.text = widget.existingTask!.description ?? '';
    }
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    // Concept: Formatting current DateTime.
    String dateTime = DateFormat('yyyy-MM-dd – kk:mm').format(DateTime.now());

    Task task = Task(
      id: widget.existingTask?.id, // If null, DB auto-generates it.
      title: _titleController.text.trim(),
      description: _descController.text.trim().isEmpty ? null : _descController.text.trim(),
      dateTime: dateTime,
      userId: widget.userId,
    );

    // Concept: Conditional CRUD.
    if (widget.existingTask == null) {
      // Concept: CREATE operation.
      await _db.insertTask(task);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Task Added!')),
      );
    } else {
      // Concept: UPDATE operation.
      await _db.updateTask(task);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Task Updated!')),
      );
    }

    setState(() => _isLoading = false);
    Navigator.pop(context); // Go back to HomeScreen.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingTask == null ? 'Add Task' : 'Edit Task'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (v) => v!.isEmpty ? 'Enter title' : null,
              ),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(labelText: 'Description (Optional)'),
                maxLines: 3,
              ),
              const SizedBox(height: 30),
              _isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                onPressed: _saveTask,
                child: Text(widget.existingTask == null ? 'Save Task' : 'Update Task'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}