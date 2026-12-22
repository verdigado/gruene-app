import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:gruene_app/app/screens/error_screen.dart';
import 'package:gruene_app/app/widgets/pull_to_refresh.dart';

class FutureLoadingScreen<T> extends StatefulWidget {
  final Future<T> Function() load;
  final T? initialData;
  final Widget Function(T data, ({void Function(T newData) update, Future<void> Function() refresh})) buildChild;
  final Widget Function(Widget child)? loadingLayoutBuilder;
  final Object? refetchKey;

  const FutureLoadingScreen({
    super.key,
    required this.load,
    this.initialData,
    required this.buildChild,
    this.loadingLayoutBuilder,
    this.refetchKey,
  });

  @override
  State<FutureLoadingScreen<T>> createState() => _FutureLoadingScreenState<T>();
}

class _FutureLoadingScreenState<T> extends State<FutureLoadingScreen<T>> {
  late Future<T> _data;

  @override
  void initState() {
    super.initState();
    final initialData = widget.initialData;
    _data = initialData != null ? SynchronousFuture(initialData) : widget.load();
  }

  @override
  void didUpdateWidget(covariant FutureLoadingScreen<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.refetchKey != oldWidget.refetchKey) {
      setState(() {});
      _data = widget.load();
    }
  }

  void _setData(T newData) {
    setState(() {});
    _data = SynchronousFuture(newData);
  }

  Future<void> _refresh() async {
    final data = _data;
    final newData = await widget.load();
    // Only set the data if the data has not been changed in the mean time (e.g. due to an update call or a load from scratch)
    if (mounted && identical(_data, data)) {
      _setData(newData);
    }
  }

  @override
  Widget build(BuildContext context) {
    final layoutBuilder = widget.loadingLayoutBuilder ?? (Widget child) => child;
    return FutureBuilder<T>(
      future: _data,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return layoutBuilder(Center(child: CircularProgressIndicator()));
        }

        final data = snapshot.data;
        if (snapshot.hasError || data is! T) {
          final errorScreen = ErrorScreen(
            error: snapshot.error ?? Exception(),
            retry: () {
              setState(() {});
              _data = widget.load();
            },
          );
          return layoutBuilder(
            LayoutBuilder(
              builder: (context, constraints) => constraints.hasBoundedHeight
                  ? PullToRefresh.fill(onRefresh: _refresh, child: errorScreen)
                  : errorScreen,
            ),
          );
        }

        return widget.buildChild(data, (update: _setData, refresh: _refresh));
      },
    );
  }
}
