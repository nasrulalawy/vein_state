import 'feed.dart';

/// Tracks [Feed] sources read within a binding context.
class BindContext {
  static final List<BindContext> _stack = [];
  static Set<Feed> _lastCollectedFeeds = {};

  final Set<Feed> feeds = {};

  static Set<Feed> get lastFeeds => _lastCollectedFeeds;

  static T bind<T>(T Function() fn) {
    final context = BindContext();
    _stack.add(context);
    try {
      return fn();
    } finally {
      _lastCollectedFeeds = Set<Feed>.from(context.feeds);
      _stack.removeLast();
    }
  }

  static T unbind<T>(T Function() fn) => fn();

  static void onRead(Feed feed) {
    if (_stack.isEmpty) return;
    _stack.last.feeds.add(feed);
  }
}
