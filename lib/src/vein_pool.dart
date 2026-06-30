import 'uprootable.dart';

/// Key for typed and optionally named plantings.
class _PlantKey {
  const _PlantKey(this.type, [this.name]);

  final Type type;
  final String? name;

  @override
  bool operator ==(Object other) {
    return other is _PlantKey && other.type == type && other.name == name;
  }

  @override
  int get hashCode => Object.hash(type, name);
}

/// Plants and draws dependencies without external service locators.
class VeinPool {
  VeinPool();

  /// App-wide pool for global dependencies.
  static final VeinPool root = VeinPool();

  final Map<_PlantKey, _Planting> _plantings = {};

  /// Plants a singleton instance of [T].
  void plant<T extends Object>(T instance) => plantNamed<T>(instance);

  /// Plants a named singleton instance of [T].
  void plantNamed<T extends Object>(T instance, {String name = 'default'}) {
    _plantKey(_PlantKey(T, name), _Planting.singleton(instance));
  }

  /// Plants a factory that creates a new [T] on every draw.
  void plantFactory<T extends Object>(T Function() factory) {
    plantFactoryNamed<T>(factory);
  }

  /// Plants a named factory.
  void plantFactoryNamed<T extends Object>(
    T Function() factory, {
    String name = 'default',
  }) {
    _plantKey(_PlantKey(T, name), _Planting.factory(factory));
  }

  /// Plants a factory that accepts one parameter on draw.
  void plantFactoryParam<T extends Object, P extends Object>(
    T Function(P param) factory, {
    String name = 'default',
  }) {
    _plantKey(
      _PlantKey(T, name),
      _Planting.factoryParam((param) => factory(param as P)),
    );
  }

  /// Plants a lazy singleton — created on first draw.
  void plantLazy<T extends Object>(T Function() factory) {
    plantLazyNamed<T>(factory);
  }

  /// Plants a named lazy singleton.
  void plantLazyNamed<T extends Object>(
    T Function() factory, {
    String name = 'default',
  }) {
    _plantKey(_PlantKey(T, name), _Planting.lazy(factory));
  }

  void _plantKey(_PlantKey key, _Planting planting) {
    if (_plantings.containsKey(key)) {
      throw StateError('Already planted: ${key.type} (${key.name})');
    }
    _plantings[key] = planting;
  }

  /// Draws a planted dependency of type [T].
  T draw<T extends Object>({String name = 'default'}) {
    return _drawKey<T>(_PlantKey(T, name));
  }

  /// Draws a named planted dependency of type [T].
  T drawNamed<T extends Object>(String name) => draw<T>(name: name);

  /// Draws a param factory planting of type [T].
  T drawWith<T extends Object, P extends Object>(
    P param, {
    String name = 'default',
  }) {
    final planting = _plantings[_PlantKey(T, name)];
    if (planting == null) {
      throw StateError('Not planted: $T ($name)');
    }
    return planting.drawWith<T, P>(param);
  }

  T _drawKey<T extends Object>(_PlantKey key) {
    final planting = _plantings[key];
    if (planting == null) {
      throw StateError('Not planted: ${key.type} (${key.name})');
    }
    return planting.draw<T>();
  }

  /// Draws a planted dependency, or null if not planted.
  T? drawOrNull<T extends Object>({String name = 'default'}) {
    return _plantings[_PlantKey(T, name)]?.draw<T>();
  }

  /// Draws a named planted dependency, or null if not planted.
  T? drawNamedOrNull<T extends Object>(String name) => drawOrNull<T>(name: name);

  /// Whether type [T] has been planted in this pool.
  bool isPlanted<T extends Object>({String name = 'default'}) {
    return _plantings.containsKey(_PlantKey(T, name));
  }

  /// Uproots [T] and calls [Uprootable.onUproot] when applicable.
  void uproot<T extends Object>({String name = 'default'}) {
    _plantings.remove(_PlantKey(T, name))?.dispose();
  }

  /// Uproots a named planting.
  void uprootNamed<T extends Object>(String name) => uproot<T>(name: name);

  /// Uproots all plantings in this pool.
  void uprootAll() {
    final plantings = _plantings.values.toList();
    _plantings.clear();
    for (final planting in plantings) {
      planting.dispose();
    }
  }
}

enum _PlantingKind { singleton, factory, lazy, factoryParam }

class _Planting {
  _Planting._({
    required this.kind,
    this.instance,
    this.factory,
    this.factoryParam,
  });

  factory _Planting.singleton(Object instance) {
    return _Planting._(kind: _PlantingKind.singleton, instance: instance);
  }

  factory _Planting.factory(Object Function() factory) {
    return _Planting._(kind: _PlantingKind.factory, factory: factory);
  }

  factory _Planting.lazy(Object Function() factory) {
    return _Planting._(kind: _PlantingKind.lazy, factory: factory);
  }

  factory _Planting.factoryParam(Object Function(Object param) factoryParam) {
    return _Planting._(
      kind: _PlantingKind.factoryParam,
      factoryParam: factoryParam,
    );
  }

  final _PlantingKind kind;
  final Object? instance;
  final Object Function()? factory;
  final Object Function(Object param)? factoryParam;
  Object? _lazyInstance;

  T draw<T extends Object>() {
    switch (kind) {
      case _PlantingKind.singleton:
        return instance! as T;
      case _PlantingKind.factory:
        return factory!() as T;
      case _PlantingKind.lazy:
        return (_lazyInstance ??= factory!()) as T;
      case _PlantingKind.factoryParam:
        throw StateError('Use drawWith for param factory plantings');
    }
  }

  T drawWith<T extends Object, P extends Object>(P param) {
    if (kind != _PlantingKind.factoryParam) {
      throw StateError('Planting is not a param factory');
    }
    return factoryParam!(param) as T;
  }

  void dispose() {
    switch (kind) {
      case _PlantingKind.singleton:
        _uprootIfNeeded(instance);
      case _PlantingKind.factory:
      case _PlantingKind.factoryParam:
        break;
      case _PlantingKind.lazy:
        _uprootIfNeeded(_lazyInstance);
        _lazyInstance = null;
    }
  }

  void _uprootIfNeeded(Object? value) {
    if (value is Uprootable) {
      value.onUproot();
    }
  }
}
