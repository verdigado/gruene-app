import 'package:flutter/material.dart';
import 'package:gruene_app/app/constants/constants.dart';
import 'package:gruene_app/app/utils/loading_overlay.dart';

enum _Layout { asIs, fill, scroll }

class PullToRefresh extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final _Layout _layout;

  const PullToRefresh({super.key, required this.onRefresh, required this.child})
    : _layout = _Layout.asIs,
      padding = null;

  const PullToRefresh.fill({super.key, required this.onRefresh, required this.child})
    : _layout = _Layout.fill,
      padding = null;

  const PullToRefresh.scroll({
    super.key,
    required this.onRefresh,
    this.padding = verticalScreenPadding,
    required this.child,
  }) : _layout = _Layout.scroll;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () => tryAndNotify(function: onRefresh, context: context, setLoading: (_) {}),
      child: switch (_layout) {
        _Layout.asIs => child,
        _Layout.fill => CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [SliverFillRemaining(hasScrollBody: false, child: child)],
        ),
        _Layout.scroll => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: padding,
          child: child,
        ),
      },
    );
  }
}
