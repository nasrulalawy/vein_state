import 'bind_context.dart';
import 'commit.dart';
import 'feed.dart';

/// A reactive storage unit. Changes flow to dependents.
class Cell<T> implements Feed {
  Cell(this._value);

  T _value;
  final Set<void Function()> _listeners = {};

  Set<void Function()> get flowListeners => _listeners;

  T get value {
    BindContext.onRead(this);
    return _value;
  }

  set value(T newValue) {
    _value = newValue;
    scheduleFlow(this);
  }

  @override
  void attach(void Function() onFlow) {
    _listeners.add(onFlow);
  }

  @override
  void detach(void Function() onFlow) {
    _listeners.remove(onFlow);
  }

  void emitFlow() {
    for (final listener in _listeners.toList()) {
      listener();
    }
  }
}
