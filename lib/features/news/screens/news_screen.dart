import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:gruene_app/app/constants/constants.dart';
import 'package:gruene_app/app/models/filter_model.dart';
import 'package:gruene_app/app/screens/future_loading_screen.dart';
import 'package:gruene_app/app/services/api/news_api_service.dart';
import 'package:gruene_app/app/utils/divisions.dart';
import 'package:gruene_app/app/utils/utils.dart';
import 'package:gruene_app/app/widgets/app_bar.dart';
import 'package:gruene_app/app/widgets/filter_bar.dart';
import 'package:gruene_app/features/news/repositories/news_repository.dart';
import 'package:gruene_app/features/news/utils/utils.dart';
import 'package:gruene_app/features/news/widgets/news_filter_dialog.dart';
import 'package:gruene_app/features/news/widgets/news_list.dart';
import 'package:gruene_app/i18n/translations.g.dart';
import 'package:gruene_app/swagger_generated_code/gruene_api.swagger.dart';

class NewsScreenContainer extends StatelessWidget {
  const NewsScreenContainer({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MainAppBar(title: t.news.title),
      body: FutureLoadingScreen(
        load: () async {
          final counts = GetIt.I<NewsApiService>().getNewsCounts();
          final divisionFilterKeys = readDivisionFilterKeys();
          await Future.wait([counts, divisionFilterKeys]);
          return (await counts, await divisionFilterKeys);
        },
        buildChild: (params, _) {
          final (counts, divisionFilterKeys) = params;
          final initialDivisionFilterKeys = divisionFilterKeys ?? [bundesverbandDivisionKey];
          return NewsScreen(counts: counts, initialDivisionFilterKeys: initialDivisionFilterKeys);
        },
      ),
    );
  }
}

class NewsScreen extends StatefulWidget {
  final NewsCounts counts;
  final List<String> initialDivisionFilterKeys;

  const NewsScreen({super.key, required this.counts, required this.initialDivisionFilterKeys});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  bool _showBookmarked = false;
  String _query = '';
  late List<Division> _selectedDivisions;
  List<NewsCategory> _selectedCategories = [];
  DateTimeRange? _dateRange;

  @override
  void initState() {
    super.initState();
    _selectedDivisions = widget.initialDivisionFilterKeys
        .map((key) => widget.counts.divisions.firstWhereOrNull((count) => count.division.divisionKey == key)?.division)
        .nonNulls
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final categories = widget.counts.categories.map((count) => count.category).toList().sortedCategories;
    final divisions = widget.counts.divisions.map((count) => count.division).toList();
    final bundesverband = divisions.bundesverband;
    final initialDivisions = bundesverband != null ? [bundesverband] : <Division>[];

    final searchFilter = FilterModel(update: (query) => setState(() => _query = query), initial: '', current: _query);
    final bookmarkFilter = FilterModel(
      update: (showBookmarked) => setState(() => _showBookmarked = showBookmarked),
      initial: false,
      current: _showBookmarked,
    );
    final divisionFilter = SelectionFilterModel(
      update: (divisions) => setState(() => _selectedDivisions = divisions),
      initial: initialDivisions,
      current: _selectedDivisions,
      values: divisions,
    );
    final categoryFilter = SelectionFilterModel<List<NewsCategory>, List<NewsCategory>>(
      update: (categories) => setState(() => _selectedCategories = categories),
      initial: [],
      current: _selectedCategories,
      values: categories,
    );
    final dateRangeFilter = FilterModel(
      update: (dateRange) => setState(() => _dateRange = dateRange),
      initial: null,
      current: _dateRange,
    );

    return Container(
      padding: screenPadding.copyWith(bottom: 0),
      child: Column(
        mainAxisSize: MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          FilterBar(
            searchFilter: searchFilter,
            bookmarkFilter: bookmarkFilter,
            modified: <FilterModel<dynamic>>[divisionFilter, categoryFilter, dateRangeFilter].modified(),
            filterDialog: NewsFilterDialog(
              divisionFilter: divisionFilter,
              categoryFilter: categoryFilter,
              dateRangeFilter: dateRangeFilter,
              getDivisionLabel: (division) {
                final count = widget.counts.divisions.firstWhere((count) => count.division.id == division.id).count;
                return '${division.shortDisplayName} ($count)';
              },
            ),
          ),
          Expanded(
            child: NewsList(
              query: _query,
              selectedDivisions: _selectedDivisions,
              selectedCategories: _selectedCategories,
              dateRange: _dateRange,
              showBookmarked: _showBookmarked,
            ),
          ),
        ],
      ),
    );
  }
}
