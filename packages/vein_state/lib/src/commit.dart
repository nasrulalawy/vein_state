import 'cell.dart';

int _commitDepth = 0;
final Set<Cell<dynamic>> _pending = {};

void scheduleFlow(Cell<dynamic> cell) {
  if (_commitDepth > 0) {
    _pending.add(cell);
    return;
  }
  cell.emitFlow();
}

/// Groups multiple [Cell] writes into a single flow cycle.
void commit(void Function() fn) {
  if (_commitDepth > 0) {
    fn();
    return;
  }

  _commitDepth++;
  try {
    fn();
  } finally {
    _commitDepth--;
    if (_commitDepth == 0 && _pending.isNotEmpty) {
      final listeners = <void Function()>{};
      for (final cell in _pending) {
        listeners.addAll(cell.flowListeners);
      }
      _pending.clear();
      for (final listener in listeners) {
        listener();
      }
    }
  }
}
