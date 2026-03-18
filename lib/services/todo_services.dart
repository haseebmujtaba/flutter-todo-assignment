import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/todo.dart';

const String _base = 'https://apimocker.com';

class TodoService {
  // GET todos — paginated, 10 per page
  static Future<List<Todo>> getTodos(int page) async {
    final uri = Uri.parse(
      '$_base/todos?_page=$page&_limit=10&_sort=id&_order=desc',
    );
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonBody = jsonDecode(response.body);
      final List<dynamic> data = jsonBody['data'];
      return data.map((e) => Todo.fromJson(e)).toList();
    } else {
      throw Exception('Failed to fetch todos (${response.statusCode})');
    }
  }

  // POST — add new todo
  static Future<Todo> addTodo(String title, String description) async {
    final uri = Uri.parse('$_base/todos');
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'title': title,
        'description': description,
        'completed': false,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final Map<String, dynamic> jsonBody = jsonDecode(response.body);
      return Todo.fromJson(jsonBody['data'] ?? jsonBody);
    } else {
      throw Exception('Failed to add todo (${response.statusCode})');
    }
  }

  // PATCH — mark done or undo
  static Future<void> toggleTodo(int id, bool completed) async {
    final uri = Uri.parse('$_base/todos/$id');
    final response = await http.patch(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'completed': completed}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update todo (${response.statusCode})');
    }
  }
}
