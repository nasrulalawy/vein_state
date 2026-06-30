# vein2

Monorepo for **Vein** — a Flutter library for managing state with `Cell`, `Branch`, and `VeinView`.

## Structure

```
vein2/
├── packages/vein_state/   # Core library
└── example/               # Demo app
```

## Getting started

```bash
# Run the demo
cd example
flutter pub get
flutter run

# Test the library
cd packages/vein_state
flutter test
```

## Documentation

Full API reference: [`packages/vein_state/README.md`](packages/vein_state/README.md).

## Vein vocabulary

| API | Purpose |
|-----|---------|
| `Cell` | Reactive storage |
| `Branch` | Derived value |
| `Pulse` | Reactive side effect |
| `commit` | Batch updates |
| `VeinView` | Reactive widget |
| `VeinPool` | Dependency injection |
| `VeinRoot` | Subtree pool host |
