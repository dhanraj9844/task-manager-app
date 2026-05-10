import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';
import '../models/task_model.dart';
import '../widgets/task_card.dart';
import '../widgets/quote_widget.dart';
import 'add_edit_task_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _firestoreService = FirestoreService();
  final _authService = AuthService();
  final User? _user = FirebaseAuth.instance.currentUser;
  String _filter = 'all';

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Logout',
                  style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm == true) {
      await _authService.logout();
      if (!mounted) return;
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const LoginScreen()));
    }
  }

  List<TaskModel> _applyFilter(List<TaskModel> tasks) {
    if (_filter == 'active') return tasks.where((t) => !t.isCompleted).toList();
    if (_filter == 'completed') return tasks.where((t) => t.isCompleted).toList();
    return tasks;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6C63FF),
        elevation: 0,
        title: const Text('My Tasks',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: _logout,
          ),
        ],
      ),
      body: Column(
        children: [
          // Motivational Quote
          const QuoteWidget(),

          // Filter Chips
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: ['all', 'active', 'completed'].map((f) {
                final sel = _filter == f;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(f[0].toUpperCase() + f.substring(1)),
                    selected: sel,
                    onSelected: (_) => setState(() => _filter = f),
                    selectedColor: const Color(0xFF6C63FF),
                    labelStyle:
                        TextStyle(color: sel ? Colors.white : Colors.black87),
                  ),
                );
              }).toList(),
            ),
          ),

          // Task List
          Expanded(
            child: StreamBuilder<List<TaskModel>>(
              stream: _firestoreService.getTasks(_user?.uid ?? ''),
              builder: (ctx, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  return Center(child: Text('Error: ${snap.error}'));
                }
                final tasks = _applyFilter(snap.data ?? []);
                if (tasks.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inbox_outlined,
                            size: 64, color: Colors.grey.shade400),
                        const SizedBox(height: 12),
                        Text(
                          _filter == 'all'
                              ? 'No tasks yet. Tap + to add!'
                              : 'No $_filter tasks.',
                          style: TextStyle(color: Colors.grey.shade500),
                        ),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: tasks.length,
                  itemBuilder: (_, i) => TaskCard(
                    task: tasks[i],
                    onToggle: () => _firestoreService.toggleComplete(
                        tasks[i].id!, tasks[i].isCompleted),
                    onEdit: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                AddEditTaskScreen(existingTask: tasks[i]))),
                    onDelete: () async {
                      await _firestoreService.deleteTask(tasks[i].id!);
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text('Task deleted'),
                          backgroundColor: Colors.red));
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF6C63FF),
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const AddEditTaskScreen())),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}