import 'package:flutter/foundation.dart';
import '../models/todo.dart';

class TodoProvider with ChangeNotifier {
  final List<Todo> _todos = [];
  Todo? _lastDeleted;

  List<Todo> get todos => _todos;
  List<Todo> get activeTodos => _todos.where((t) => !t.isDone).toList();
  List<Todo> get doneTodos => _todos.where((t) => t.isDone).toList();

  void addTodo(String title) {
    if (title.trim().length >= 3) {
      _todos.add(Todo(title: title.trim()));
      notifyListeners();
    }
  }

  void toggleTodoStatus(int index) {
    _todos[index].isDone = !_todos[index].isDone;
    notifyListeners();
  }

  void deleteTodoAt(int index) {
    _lastDeleted = _todos[index];
    _todos.removeAt(index);
    notifyListeners();
  }

  void undoDelete() {
    if (_lastDeleted != null) {
      _todos.add(_lastDeleted!);
      _lastDeleted = null;
      notifyListeners();
    }
  }
}
