# vein_state

**Vein** manages Flutter state through data flow between `Cell`, `Branch`, and widgets.

Store values in **Cell**, derive with **Branch**, and let changes flow to the UI through **VeinView**.

## Concepts

| Name | Role |
|------|------|
| `Cell<T>` | Reactive storage unit |
| `Branch<T>` | Derived value from other Cells/Branches |
| `Pulse` | Side effect that re-runs when feeds change |
| `commit()` | Groups multiple Cell writes into one flow cycle |
| `VeinView` | Widget that rebuilds when feeds change |
| `VeinPool` | Plants and draws dependencies (DI) |
| `VeinRoot` | Hosts a `VeinPool` for a widget subtree |
| `Uprootable` | Cleanup hook when a planting is uprooted |
| `BindContext` | Records feeds read within a context |
| `Feed` | Reactive source that can be read and subscribed to |

### Flow

1. **Write** to a `Cell` → value changes → flow reaches all dependents.
2. **Read** a `Cell`/`Branch` inside a bind context → source is recorded as a **feed**.
3. When flow arrives → `Branch` recomputes, `Pulse` re-runs, `VeinView` rebuilds.

## Installation

Add to `pubspec.yaml`:

```yaml
dependencies:
  vein_state:
    path: ../packages/vein_state   # local monorepo
```

Or from pub.dev (once published):

```yaml
dependencies:
  vein_state: ^0.1.0
```

## Quick start

```dart
import 'package:vein_state/vein_state.dart';

final count = Cell(0);
final doubled = Branch(() => count.value * 2);

// Side effect
final stop = Pulse(() {
  print('Count: ${count.value}');
});

// In the widget tree
VeinView(
  builder: (context) => Text('${doubled.value}'),
);

count.value = 1;
stop(); // stop the pulse
```

## Cell

A `Cell` holds a single value. Changes trigger flow to dependents.

```dart
final name = Cell('Vein');

name.value = 'Vein State';
print(name.value); // Vein State
```

### Immutability rules

A `Cell` may hold mutable objects (e.g. `List`), but **only a new assignment** triggers flow:

```dart
final todos = Cell<List<String>>(['a']);

// Triggers flow
todos.value = [...todos.value, 'b'];

// Does not trigger flow — in-place mutation is not detected
todos.value.add('c'); // avoid this pattern
```

## Branch

A `Branch` lazily computes a derived value and caches it until its feeds change.

```dart
final count = Cell(0);
final isEven = Branch(() => count.value.isEven);
final label = Branch(() => isEven.value ? 'Even' : 'Odd');
```

Branches can depend on other branches.

## commit

Use `commit` when writing to multiple `Cells` at once so only **one** flow happens at the end:

```dart
commit(() {
  firstName.value = 'Ada';
  lastName.value = 'Lovelace';
});
```

## Pulse

`Pulse` runs a callback and re-runs it whenever feeds read inside it change.

```dart
final stop = Pulse(() {
  print('Remaining: ${remaining.value}');
});

// Always stop when no longer needed
stop();
```

Keep the `stop` handle and call it in your scope/widget `dispose`.

## VeinView

`VeinView` rebuilds automatically when `Cells` or `Branches` read in `builder` receive flow.

```dart
VeinView(
  builder: (context) {
    return Text(
      '${count.value}',
      style: Theme.of(context).textTheme.headlineLarge,
    );
  },
)
```

`builder` runs inside `build()`, so it is safe to use `Theme.of`, `MediaQuery`, and other inherited widgets.

## VeinPool

`VeinPool` plants and draws dependencies — Vein's built-in DI, no external service locator needed.

```dart
final pool = VeinPool();

pool.plant<AuthService>(AuthService());
pool.plantFactory<TodosScope>(TodosScope.new);
pool.plantLazy<Database>(Database.connect);

final auth = pool.draw<AuthService>();
```

| Method | Role |
|--------|------|
| `plant<T>(instance)` | Singleton |
| `plantFactory<T>(factory)` | New instance on every `draw` |
| `plantLazy<T>(factory)` | Lazy singleton |
| `plantNamed<T>(instance, {name})` | Named singleton |
| `plantFactoryNamed<T>(factory, {name})` | Named factory |
| `plantFactoryParam<T, P>(factory, {name})` | Factory with parameter |
| `draw<T>({name})` | Resolve dependency |
| `drawNamed<T>(name)` | Resolve named dependency |
| `drawWith<T, P>(param, {name})` | Resolve param factory |
| `drawOrNull<T>({name})` | Resolve or null |
| `isPlanted<T>({name})` | Check registration |
| `uproot<T>({name})` | Remove and cleanup |
| `uprootAll()` | Clear the pool |

`VeinPool.root` is available for app-wide dependencies:

```dart
void main() {
  VeinPool.root.plant<AppConfig>(AppConfig());
  runApp(const MyApp());
}
```

### Named plantings

```dart
pool.plantNamed<Logger>(ConsoleLogger(), name: 'console');
pool.plantNamed<Logger>(FileLogger(), name: 'file');

pool.drawNamed<Logger>('console');
```

### Param factory

```dart
pool.plantFactoryParam<String, int>((id) => 'item-$id');
pool.drawWith<String, int>(42); // item-42
```

### Uprootable

Implement `Uprootable` to cleanup when uprooted (e.g. stop a `Pulse`):

```dart
class TodosScope implements Uprootable {
  late final void Function() _stop = Pulse(() { ... });

  @override
  void onUproot() => _stop();
}
```

## VeinRoot

`VeinRoot` hosts a `VeinPool` for a subtree. Use `VeinRoot.draw` to resolve dependencies from the nearest pool (falls back to `VeinPool.root`):

```dart
VeinRoot(
  pool: VeinPool()..plant<CounterScope>(CounterScope()),
  child: const CounterPage(),
);

// Inside the subtree
final scope = VeinRoot.draw<CounterScope>(context);
```

When a local `VeinRoot` is disposed, it calls `uprootAll()` on its pool by default (`uprootOnDispose: true`).

## Scope pattern

Group Cells and Branches in a single scope class:

```dart
class CounterScope {
  final count = Cell(0);
  late final Branch<String> parity = Branch(
    () => count.value.isEven ? 'Even' : 'Odd',
  );

  void increment() => count.value++;
}
```

## BindContext

For advanced use, `BindContext.bind` records feeds read inside a function. `BindContext.unbind` reads without recording feeds.

```dart
BindContext.bind(() {
  count.value;
  label.value;
});
// BindContext.lastFeeds contains the feeds that were read
```

## Limitations

- **Circular branches** throw `CircularBranchError`. Avoid A → B → A dependencies.
- **Async** is not available in v1 (`AwaitCell` planned for v2).
- **`Pulse`** must be stopped — use `Uprootable` with `VeinPool` or call `stop()` manually.

## Full example

See the demo app in the [`example/`](../../example/) folder of this monorepo:

- **Counter** — `Cell`, `Branch`, `VeinView`, `VeinPool`
- **Todos** — list `Cell`, filter `Branch`, `Pulse`, `VeinPool`

Run the demo:

```bash
cd example
flutter run
```

## License

MIT — see [LICENSE](LICENSE).
