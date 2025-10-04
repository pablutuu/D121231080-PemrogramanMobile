import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/todo_provider.dart';
import '../models/todo.dart';

enum TodoFilter { all, active, done }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  TodoFilter _filter = TodoFilter.all;

  List<Todo> _applyFilter(TodoProvider p) {
    switch (_filter) {
      case TodoFilter.active:
        return p.active;
      case TodoFilter.done:
        return p.done;
      case TodoFilter.all:
        return p.todos;
    }
  }

  void _showAddSheet(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final controller = TextEditingController();

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
          top: 8,
        ),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Tambah Tugas', style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 12),
              TextFormField(
                controller: controller,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Judul tugas',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                (v == null || v.trim().length < 3) ? 'Minimal 3 karakter' : null,
                onFieldSubmitted: (_) => _submit(ctx, formKey, controller),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  icon: const Icon(Icons.add),
                  label: const Text('Tambahkan'),
                  onPressed: () => _submit(ctx, formKey, controller),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submit(BuildContext ctx, GlobalKey<FormState> key, TextEditingController c) {
    if (!key.currentState!.validate()) return;
    Provider.of<TodoProvider>(ctx, listen: false).addTodo(c.text);
    Navigator.pop(ctx); // tutup sheet
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Tugas ditambahkan')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TodoProvider>();
    final todos = _applyFilter(p);

    return Scaffold(
      appBar: AppBar(
        title: const Text('To-Do Mini | Pablutuu'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(34),
          child: Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
            child: Row(
              children: [
                _Chip(
                  label: 'All',
                  selected: _filter == TodoFilter.all,
                  onTap: () => setState(() => _filter = TodoFilter.all),
                ),
                const SizedBox(width: 8),
                _Chip(
                  label: 'Active (${p.activeCount})',
                  selected: _filter == TodoFilter.active,
                  onTap: () => setState(() => _filter = TodoFilter.active),
                ),
                const SizedBox(width: 8),
                _Chip(
                  label: 'Done (${p.done.length})',
                  selected: _filter == TodoFilter.done,
                  onTap: () => setState(() => _filter = TodoFilter.done),
                ),
              ],
            ),
          ),
        ),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),

      body: todos.isEmpty
          ? _EmptyState(
        message: _filter == TodoFilter.done
            ? 'Belum ada tugas selesai.'
            : 'Belum ada tugas. Tekan tombol “Tambah”.',
      )
          : ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        itemCount: todos.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final item = todos[i];
          // indeks asli di provider (karena bisa sedang ter-filter)
          final originalIndex = p.todos.indexOf(item);

          return Dismissible(
            key: ValueKey(item.hashCode.toString() + item.title),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(Icons.delete,
                  color: Theme.of(context).colorScheme.onErrorContainer),
            ),
            onDismissed: (_) {
              p.removeTodo(originalIndex);
              ScaffoldMessenger.of(context)
                ..clearSnackBars()
                ..showSnackBar(
                  SnackBar(
                    content: const Text('Item dihapus'),
                    action: SnackBarAction(
                      label: 'UNDO',
                      onPressed: () => p.undoDelete(),
                    ),
                  ),
                );
            },
            child: Card(
              elevation: 0,
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: CheckboxListTile(
                value: item.isDone,
                onChanged: (_) => p.toggleTodo(originalIndex),
                title: Text(
                  item.title,
                  style: TextStyle(
                    decoration: item.isDone
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                ),
                secondary: const Icon(Icons.drag_indicator),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _Chip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      selectedColor: Theme.of(context).colorScheme.primaryContainer,
      side: BorderSide(
        color: selected
            ? Colors.transparent
            : Theme.of(context).colorScheme.outlineVariant,
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String message;
  const _EmptyState({required this.message});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.checklist_rtl,
                size: 72, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
