import 'package:flutter/widgets.dart';

import '../bind_context.dart';
import '../feed.dart';

/// Rebuilds when [Feed] sources read in [builder] flow.
class VeinView extends StatefulWidget {
  const VeinView({super.key, required this.builder});

  final Widget Function(BuildContext context) builder;

  @override
  State<VeinView> createState() => _VeinViewState();
}

class _VeinViewState extends State<VeinView> {
  final Set<Feed> _feeds = {};

  @override
  void dispose() {
    _unbind();
    super.dispose();
  }

  void _unbind() {
    for (final feed in _feeds) {
      feed.detach(_onFeedFlow);
    }
    _feeds.clear();
  }

  void _syncFeeds(Set<Feed> collected) {
    if (_feeds.length == collected.length && _feeds.containsAll(collected)) {
      return;
    }
    _unbind();
    _feeds.addAll(collected);
    for (final feed in collected) {
      feed.attach(_onFeedFlow);
    }
  }

  void _onFeedFlow() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    late Widget child;
    BindContext.bind(() {
      child = widget.builder(context);
    });
    _syncFeeds(BindContext.lastFeeds);
    return child;
  }
}
