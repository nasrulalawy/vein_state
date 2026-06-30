import 'package:flutter/widgets.dart';

import '../vein_pool.dart';

class _VeinRootScope extends InheritedWidget {
  const _VeinRootScope({
    required this.pool,
    required super.child,
  });

  final VeinPool pool;

  @override
  bool updateShouldNotify(covariant _VeinRootScope oldWidget) {
    return pool != oldWidget.pool;
  }
}

/// Hosts a [VeinPool] for a widget subtree.
class VeinRoot extends StatefulWidget {
  const VeinRoot({
    super.key,
    required this.pool,
    required this.child,
    this.uprootOnDispose = true,
  });

  final VeinPool pool;
  final Widget child;

  /// Uproots all plantings in [pool] when this root is disposed.
  final bool uprootOnDispose;

  static VeinPool poolOf(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_VeinRootScope>();
    assert(scope != null, 'No VeinRoot found in context');
    return scope!.pool;
  }

  static VeinPool? maybePoolOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_VeinRootScope>()
        ?.pool;
  }

  /// Draws [T] from the nearest [VeinRoot] pool, then falls back to [VeinPool.root].
  static T draw<T extends Object>(BuildContext context, {String name = 'default'}) {
    final pool = maybePoolOf(context);
    if (pool != null && pool.isPlanted<T>(name: name)) {
      return pool.draw<T>(name: name);
    }
    return VeinPool.root.draw<T>(name: name);
  }

  /// Draws a named dependency from the nearest pool or [VeinPool.root].
  static T drawNamed<T extends Object>(BuildContext context, String name) {
    return draw<T>(context, name: name);
  }

  /// Draws [T] from the nearest pool or root, or null if not planted.
  static T? drawOrNull<T extends Object>(
    BuildContext context, {
    String name = 'default',
  }) {
    final pool = maybePoolOf(context);
    if (pool != null) {
      final local = pool.drawOrNull<T>(name: name);
      if (local != null) return local;
    }
    return VeinPool.root.drawOrNull<T>(name: name);
  }

  @override
  State<VeinRoot> createState() => _VeinRootState();
}

class _VeinRootState extends State<VeinRoot> {
  @override
  void dispose() {
    if (widget.uprootOnDispose) {
      widget.pool.uprootAll();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _VeinRootScope(
      pool: widget.pool,
      child: widget.child,
    );
  }
}
