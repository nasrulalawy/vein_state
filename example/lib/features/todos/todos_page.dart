import 'package:flutter/material.dart';
import 'package:vein_state/vein_state.dart';

import 'todo.dart';
import 'todos_scope.dart';

class TodosPage extends StatefulWidget {
  const TodosPage({super.key});

  @override
  State<TodosPage> createState() => _TodosPageState();
}

class _TodosPageState extends State<TodosPage> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = VeinRoot.draw<TodosScope>(context);

    return Scaffold(
      appBar: AppBar(
        title: VeinView(
          builder: (context) => Text('Todos (${scope.remaining.value})'),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Add a todo...',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (value) {
                      scope.add(value);
                      _controller.clear();
                    },
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () {
                    scope.add(_controller.text);
                    _controller.clear();
                  },
                  child: const Text('Add'),
                ),
              ],
            ),
          ),
          const _FilterBar(),
          const Divider(height: 1),
          Expanded(
            child: VeinView(
              builder: (context) {
                final items = scope.visible.value;
                if (items.isEmpty) {
                  return const Center(child: Text('Empty'));
                }
                return ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final todo = items[index];
                    return _TodoTile(todo: todo);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar();

  @override
  Widget build(BuildContext context) {
    final scope = VeinRoot.draw<TodosScope>(context);

    return VeinView(
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SegmentedButton<TodoFilter>(
            segments: const [
              ButtonSegment(value: TodoFilter.all, label: Text('All')),
              ButtonSegment(value: TodoFilter.active, label: Text('Active')),
              ButtonSegment(value: TodoFilter.done, label: Text('Done')),
            ],
            selected: {scope.filter.value},
            onSelectionChanged: (selection) {
              scope.setFilter(selection.first);
            },
          ),
        );
      },
    );
  }
}

class _TodoTile extends StatelessWidget {
  const _TodoTile({required this.todo});

  final Todo todo;

  @override
  Widget build(BuildContext context) {
    final scope = VeinRoot.draw<TodosScope>(context);

    return ListTile(
      leading: Checkbox(
        value: todo.done,
        onChanged: (_) => scope.toggle(todo.id),
      ),
      title: Text(
        todo.title,
        style: TextStyle(
          decoration: todo.done ? TextDecoration.lineThrough : null,
        ),
      ),
      trailing: IconButton(
        icon: const Icon(Icons.delete_outline),
        onPressed: () => scope.remove(todo.id),
      ),
    );
  }
}
