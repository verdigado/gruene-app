import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:gruene_app/app/services/api/news_api_service.dart';
import 'package:gruene_app/app/widgets/paged_list.dart';
import 'package:gruene_app/features/news/widgets/news_card.dart';
import 'package:gruene_app/i18n/translations.g.dart';
import 'package:gruene_app/swagger_generated_code/gruene_api.swagger.dart';

class NewsList extends StatelessWidget {
  final String query;
  final bool showBookmarked;
  final List<Division> selectedDivisions;
  final List<NewsCategory> selectedCategories;
  final DateTimeRange? dateRange;

  const NewsList({
    super.key,
    required this.query,
    required this.showBookmarked,
    required this.selectedDivisions,
    required this.selectedCategories,
    required this.dateRange,
  });

  @override
  Widget build(BuildContext context) {
    final divisionKeys = selectedDivisions.map((division) => division.divisionKey).toList();
    final categoryIds = selectedCategories.map((category) => category.id).toList();
    return PagedList<News>(
      refetchKey: [query, showBookmarked, divisionKeys, categoryIds, dateRange],
      fetchPage: (offset, limit) => GetIt.I<NewsApiService>().getNews(
        query: query,
        bookmarked: showBookmarked,
        divisionKeys: divisionKeys,
        categoryIds: categoryIds,
        start: dateRange?.start,
        end: dateRange?.end,
        offset: offset,
        limit: limit,
      ),
      itemBuilder: (context, news, _) => NewsCard(key: ValueKey(news.id), news: news),
      noResultsMessage: t.news.noResults,
    );
  }
}
