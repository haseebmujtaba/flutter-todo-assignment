import 'package:flutter/material.dart';
import '../models/todo.dart';
import '../services/todo_services.dart';
import 'add_todo_screen.dart';

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  final List<Todo> _todos = [];
  final ScrollController _scrollController = ScrollController();

  int _page = 1;
  bool _isLoading = false;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _loadTodos();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300) {
      _loadTodos();
    }
  }

  Future<void> _loadTodos() async {
    if (_isLoading || !_hasMore) return;

    setState(() => _isLoading = true);

    try {
      final newTodos = await TodoService.getTodos(_page);
      setState(() {
        _page++;
        _todos.addAll(newTodos);
        if (newTodos.length < 10) _hasMore = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not load todos: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _onRefresh() async {
    setState(() {
      _todos.clear();
      _page = 1;
      _hasMore = true;
    });
    await _loadTodos();
  }

  Future<void> _toggleTodo(int index) async {
    final todo = _todos[index];
    final newValue = !todo.completed;

    // Update UI instantly
    setState(() {
      _todos[index] = todo.copyWith(completed: newValue);
    });

    try {
      await TodoService.toggleTodo(todo.id, newValue);
    } catch (e) {
      // API may reject updates on seeded data — keep UI change anyway
    }
  }

  Future<void> _openAddTodo() async {
    final Todo? newTodo = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddTodoScreen()),
    );

    if (newTodo != null) {
      setState(() {
        _todos.insert(0, newTodo);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('To Do List'),
        centerTitle: true,
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddTodo,
        backgroundColor: Colors.indigo,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: _todos.isEmpty && _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _todos.isEmpty
            ? const Center(child: Text('No todos found.'))
            : ListView.builder(
                controller: _scrollController,
                itemCount: _todos.length + (_isLoading ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == _todos.length) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  final todo = _todos[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    elevation: 2,
                    child: ListTile(
                      leading: Checkbox(
                        value: todo.completed,
                        activeColor: Colors.indigo,
                        onChanged: (_) => _toggleTodo(index),
                      ),
                      title: Text(
                        todo.title,
                        style: TextStyle(
                          decoration: todo.completed
                              ? TextDecoration.lineThrough
                              : null,
                          fontWeight: FontWeight.bold,
                          color: todo.completed ? Colors.grey : Colors.black,
                        ),
                      ),
                      subtitle: Text(
                        todo.description,
                        style: TextStyle(
                          color: todo.completed ? Colors.grey : Colors.black54,
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
