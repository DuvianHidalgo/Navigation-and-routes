// ...existing code...
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../widgets/task_item.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<dynamic> _tasks = [];
  final TextEditingController _controller = TextEditingController();
  double _buttonSize = 50;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _tasks = prefs.getStringList('tasks')?.map((t) => jsonDecode(t)).toList() ?? [];
    });
  }

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final taskStrings = _tasks.map((task) => jsonEncode(task)).toList();
    await prefs.setStringList('tasks', taskStrings);
  }

  void _addTask() {
    if (_controller.text.isNotEmpty) {
      setState(() {
        _tasks.add({"text": _controller.text, "completed": false});
        _controller.clear();
      });
      _animateButton();
      _saveTasks();
    }
  }

  void _toggleTask(int index) {
    setState(() {
      _tasks[index]['completed'] = !_tasks[index]['completed'];
    });
    _saveTasks();
  }

  void _deleteTask(int index) {
    setState(() {
      _tasks.removeAt(index);
    });
    _saveTasks();
  }

  // { changed code } — guarda la edición y persiste en SharedPreferences
  void _editTask(int index, String newText) {
    setState(() {
      _tasks[index]['text'] = newText;
    });
    _saveTasks();
  }

  void _animateButton() {
    setState(() => _buttonSize = 70);
    Future.delayed(const Duration(milliseconds: 200), () {
      setState(() => _buttonSize = 50);
    });
  }

  Future<void> _logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('loggedIn', false);
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mis Tareas 📝"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(labelText: "Nueva tarea"),
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: _buttonSize,
                  height: _buttonSize,
                  child: ElevatedButton(
                    onPressed: _addTask,
                    child: const Icon(Icons.add),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _tasks.length,
              itemBuilder: (_, index) {
                final task = _tasks[index];
                return TaskItem(
                  text: task['text'],
                  completed: task['completed'],
                  onToggle: () => _toggleTask(index),
                  onDelete: () => _deleteTask(index),
                  onEdit: (nuevo) => _editTask(index, nuevo),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
