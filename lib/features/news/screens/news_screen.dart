import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:gruene_app/app/constants/constants.dart';
import 'package:gruene_app/app/models/filter_model.dart';
import 'package:gruene_app/app/screens/future_loading_screen.dart';
import 'package:gruene_app/app/services/api/news_api_service.dart';
import 'package:gruene_app/app/utils/divisions.dart';
import 'package:gruene_app/app/widgets/app_bar.dart';
import 'package:gruene_app/app/widgets/filter_bar.dart';
import 'package:gruene_app/features/news/repository/news_repository.dart';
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
          final divisionFilter = loadDivisionFilter();
          await Future.wait([counts, divisionFilter]);
          return (await counts, await divisionFilter);
        },
        buildChild: (params, _) {
          final (counts, divisionFilter) = params;
          return NewsScreen(
            counts: counts,
            defaultDivisions: divisionFilter.defaults,
            initialDivisions: divisionFilter.initial,
          );
        },
      ),
    );
  }
}

class NewsScreen extends StatefulWidget {
  final NewsCounts counts;
  final List<Division> defaultDivisions;
  final List<Division> initialDivisions;

  const NewsScreen({super.key, required this.counts, required this.defaultDivisions, required this.initialDivisions});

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
    _selectedDivisions = widget.initialDivisions;
  }

  @override
  Widget build(BuildContext context) {
    final categories = widget.counts.categoriesWithNews.sortedCategories;
    final divisions = {
      ...widget.counts.divisionsWithNews,
      ...widget.defaultDivisions,
      ...widget.initialDivisions,
    }.toList();

    final searchFilter = FilterModel(update: (query) => setState(() => _query = query), initial: '', current: _query);
    final bookmarkFilter = FilterModel(
      update: (showBookmarked) => setState(() => _showBookmarked = showBookmarked),
      initial: false,
      current: _showBookmarked,
    );
    final divisionFilter = SelectionFilterModel(
      update: (divisions) => setState(() => _selectedDivisions = divisions),
      initial: widget.defaultDivisions,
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
              getDivisionLabel: (division) => '${division.shortDisplayName} (${widget.counts.countOf(division)})',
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
