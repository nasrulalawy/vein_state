import 'bind_context.dart';
import 'feed.dart';

/// Thrown when [Branch] instances depend on each other in a cycle.
class CircularBranchError extends StateError {
  CircularBranchError(this.branch)
      : super('Circular Branch dependency detected: $branch');

  final Branch<dynamic> branch;
}

/// A derived value that branches from [Feed] sources.
class Branch<T> implements Feed {
  Branch(this._compute);

  static final Set<Branch<dynamic>> _refreshing = {};

  final T Function() _compute;
  final Set<void Function()> _listeners = {};
  final Set<Feed> _feeds = {};

  T? _cached;
  bool _dirty = true;

  T get value {
    BindContext.onRead(this);
    if (_dirty) {
      _refresh();
    }
    return _cached as T;
  }

  void _refresh() {
    if (_refreshing.contains(this)) {
      throw CircularBranchError(this);
    }

    _refreshing.add(this);
    try {
      for (final feed in _feeds) {
        feed.detach(_handleFeedFlow);
      }
      _feeds.clear();

      _cached = BindContext.bind(_compute);
      final collected = BindContext.lastFeeds;
      for (final feed in collected) {
        _feeds.add(feed);
        feed.attach(_handleFeedFlow);
      }

      _dirty = false;
    } finally {
      _refreshing.remove(this);
    }
  }

  void _handleFeedFlow() {
    _dirty = true;
    _emitFlow();
  }

  void _emitFlow() {
    for (final listener in _listeners.toList()) {
      listener();
    }
  }

  @override
  void attach(void Function() onFlow) {
    if (_dirty) {
      _refresh();
    }
    _listeners.add(onFlow);
  }

  @override
  void detach(void Function() onFlow) {
    _listeners.remove(onFlow);
  }
}
