import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/todo_provider.dart';

enum FilterType { all, active, done }

class TodoScreen extends StatefulWidget {
  const TodoScreen({Key? key}) : super(key: key);

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  final _controller = TextEditingController();
  FilterType _filter = FilterType.all;

  @override
  Widget build(BuildContext context) {
    final todoProvider = Provider.of<TodoProvider>(context);

    List todos;
    switch (_filter) {
      case FilterType.active:
        todos = todoProvider.activeTodos;
        break;
      case FilterType.done:
        todos = todoProvider.doneTodos;
        break;
      default:
        todos = todoProvider.todos;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('To-Do Mini (Provider)'),
        actions: [
          PopupMenuButton<FilterType>(
            onSelected: (value) {
              setState(() => _filter = value);
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: FilterType.all, child: Text('All')),
              const PopupMenuItem(value: FilterType.active, child: Text('Active')),
              const PopupMenuItem(value: FilterType.done, child: Text('Done')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Input Tambah Tugas
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Tambah tugas...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    todoProvider.addTodo(_controller.text);
                    _controller.clear();
                  },
                  child: const Text('Tambah'),
                ),
              ],
            ),
          ),

          // Jumlah tugas aktif
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              'Jumlah tugas aktif: ${todoProvider.activeTodos.length}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),

          // Daftar Tugas
          Expanded(
            child: todos.isEmpty
                ? const Center(child: Text('Belum ada tugas.'))
                : ListView.builder(
                    itemCount: todos.length,
                    itemBuilder: (context, index) {
                      final todo = todos[index];
                      final todoIndex = todoProvider.todos.indexOf(todo);

                      return ListTile(
                        leading: Checkbox(
                          value: todo.isDone,
                          onChanged: (_) {
                            todoProvider.toggleTodoStatus(todoIndex);
                          },
                        ),
                        title: Text(
                          todo.title,
                          style: TextStyle(
                            decoration: todo.isDone
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            todoProvider.deleteTodoAt(todoIndex);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text('Item dihapus'),
                                action: SnackBarAction(
                                  label: 'Undo',
                                  onPressed: () {
                                    todoProvider.undoDelete();
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
