import 'package:vein_state/vein_state.dart';

import 'todo.dart';

enum TodoFilter { all, active, done }

class TodosScope implements Uprootable {
  TodosScope() {
    _stopPulse = Pulse(() {
      final remaining = todos.value.where((t) => !t.done).length;
      // ignore: avoid_print
      print('[Vein] active todos: $remaining');
    });
  }

  late final void Function() _stopPulse;

  final todos = Cell<List<Todo>>([
    const Todo(id: 1, title: 'Learn Cell'),
    const Todo(id: 2, title: 'Try Branch'),
    const Todo(id: 3, title: 'Build VeinView'),
  ]);

  final filter = Cell(TodoFilter.all);
  int _nextId = 4;

  late final Branch<List<Todo>> visible = Branch(() {
    final list = todos.value;
    switch (filter.value) {
      case TodoFilter.active:
        return list.where((t) => !t.done).toList();
      case TodoFilter.done:
        return list.where((t) => t.done).toList();
      case TodoFilter.all:
        return list;
    }
  });

  late final Branch<int> remaining = Branch(
    () => todos.value.where((t) => !t.done).length,
  );

  @override
  void onUproot() => _stopPulse();

  void add(String title) {
    if (title.trim().isEmpty) return;
    commit(() {
      todos.value = [
        ...todos.value,
        Todo(id: _nextId++, title: title.trim()),
      ];
    });
  }

  void toggle(int id) {
    todos.value = todos.value
        .map((t) => t.id == id ? t.copyWith(done: !t.done) : t)
        .toList();
  }

  void remove(int id) {
    todos.value = todos.value.where((t) => t.id != id).toList();
  }

  void setFilter(TodoFilter value) {
    filter.value = value;
  }
}
