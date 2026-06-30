class Todo {
  const Todo({
    required this.id,
    required this.title,
    this.done = false,
  });

  final int id;
  final String title;
  final bool done;

  Todo copyWith({String? title, bool? done}) {
    return Todo(
      id: id,
      title: title ?? this.title,
      done: done ?? this.done,
    );
  }
}
