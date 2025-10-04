import 'package:flutter/foundation.dart';
import '../models/todo.dart';

class TodoProvider with ChangeNotifier {
  final List<Todo> _todos = [];
  List<Todo> get todos => List.unmodifiable(_todos);

  // cache untuk undo
  Todo? _recentlyDeleted;
  int? _recentlyDeletedIndex;

  void addTodo(String title) {
    if (title.trim().length < 3) return;
    _todos.add(Todo(title: title.trim()));
    notifyListeners();
  }

  void toggleTodo(int index) {
    _todos[index].isDone = !_todos[index].isDone;
    notifyListeners();
  }

  void removeTodo(int index) {
    _recentlyDeleted = _todos[index];
    _recentlyDeletedIndex = index;
    _todos.removeAt(index);
    notifyListeners();
  }

  bool undoDelete() {
    if (_recentlyDeleted == null || _recentlyDeletedIndex == null) return false;
    _todos.insert(_recentlyDeletedIndex!, _recentlyDeleted!);
    _recentlyDeleted = null;
    _recentlyDeletedIndex = null;
    notifyListeners();
    return true;
  }

  List<Todo> get active => _todos.where((t) => !t.isDone).toList();
  List<Todo> get done => _todos.where((t) => t.isDone).toList();
  int get activeCount => _todos.where((t) => !t.isDone).length;
}
