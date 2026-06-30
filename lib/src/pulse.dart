import 'bind_context.dart';
import 'feed.dart';

/// Starts a reactive side effect. Returns [stop] to detach.
void Function() Pulse(void Function() callback) {
  final instance = _Pulse(callback);
  instance._run();
  return instance.stop;
}

class _Pulse {
  _Pulse(this._callback);

  final void Function() _callback;
  final Set<Feed> _feeds = {};
  bool _active = true;

  void _run() {
    if (!_active) return;

    for (final feed in _feeds) {
      feed.detach(_onFeedFlow);
    }
    _feeds.clear();

    BindContext.bind(_callback);
    final collected = BindContext.lastFeeds;
    for (final feed in collected) {
      _feeds.add(feed);
      feed.attach(_onFeedFlow);
    }
  }

  void _onFeedFlow() {
    _run();
  }

  void stop() {
    if (!_active) return;
    _active = false;
    for (final feed in _feeds) {
      feed.detach(_onFeedFlow);
    }
    _feeds.clear();
  }
}
