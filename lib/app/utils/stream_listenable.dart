import 'dart:async';

import 'package:flutter/foundation.dart';

/// Notifies its listeners whenever any of [streams] emits, e.g. to refresh a `GoRouter` on bloc state changes.
class StreamListenable extends ChangeNotifier {
  late final List<StreamSubscription<dynamic>> _subscriptions;

  StreamListenable(Iterable<Stream<dynamic>> streams) {
    _subscriptions = streams.map((stream) => stream.listen((_) => notifyListeners())).toList();
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }
}
