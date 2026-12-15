import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:gruene_app/app/constants/constants.dart';
import 'package:gruene_app/app/screens/error_screen.dart';
import 'package:gruene_app/i18n/translations.g.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

class PagedList<T> extends StatefulWidget {
  final Future<List<T>> Function(int offset, int limit) fetchPage;
  final List<Object?> refetchKey;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final String noResultsMessage;
  final int pageSize;

  const PagedList({
    super.key,
    required this.fetchPage,
    this.refetchKey = const [],
    required this.itemBuilder,
    required this.noResultsMessage,
    this.pageSize = 20,
  });

  @override
  State<PagedList<T>> createState() => _PagedListState<T>();
}

class _PagedListState<T> extends State<PagedList<T>> {
  late final _controller = PagingController<int, T>(
    getNextPageKey: (state) {
      if (state.keys == null) return 0;
      return state.pages!.last.length < widget.pageSize ? null : state.keys!.last + widget.pageSize;
    },
    fetchPage: (offset) => widget.fetchPage(offset, widget.pageSize),
  );

  @override
  void didUpdateWidget(PagedList<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!const DeepCollectionEquality().equals(widget.refetchKey, oldWidget.refetchKey)) _controller.refresh();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: () async => _controller.refresh(),
    child: PagingListener(
      controller: _controller,
      builder: (context, state, fetchNextPage) => PagedListView<int, T>(
        state: state,
        fetchNextPage: fetchNextPage,
        builderDelegate: PagedChildBuilderDelegate(
          itemBuilder: widget.itemBuilder,
          noItemsFoundIndicatorBuilder: (_) =>
              ErrorScreen(errorMessage: widget.noResultsMessage, retry: _controller.refresh),
          firstPageErrorIndicatorBuilder: (_) =>
              ErrorScreen(error: state.error ?? Exception(), retry: _controller.refresh),
          newPageErrorIndicatorBuilder: (_) => NewPageErrorIndicator(onTap: fetchNextPage),
        ),
      ),
    ),
  );
}

class NewPageErrorIndicator extends StatelessWidget {
  const NewPageErrorIndicator({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: verticalScreenPadding,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(t.error.tapToRetry, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          const Icon(Icons.refresh_outlined, size: 16),
        ],
      ),
    ),
  );
}
