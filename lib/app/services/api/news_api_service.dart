import 'package:flutter/material.dart';
import 'package:gruene_app/app/services/api/base_api_service.dart';
import 'package:gruene_app/swagger_generated_code/gruene_api.swagger.dart';

class NewsApiService extends BaseApiService {
  Future<News> getNewsById(String newsId) async => send(request: (api) => api.v1NewsNewsIdGet(newsId: newsId));

  Future<List<News>> getNews({
    String? query,
    bool bookmarked = false,
    List<String> divisionKeys = const [],
    List<String> categoryIds = const [],
    DateTimeRange? dateRange,
    int? offset,
    int? limit,
  }) async => send(
    request: (api) => api.v1NewsGet(
      search: query,
      offset: offset,
      limit: limit,
      bookmarked: bookmarked ? V1NewsGetBookmarked.$true : null,
      divisionKeys: divisionKeys.isEmpty ? null : divisionKeys,
      categories: categoryIds.isEmpty ? null : categoryIds,
      createdAfter: dateRange?.start,
      // The end date is the last included day, so only exclude news from the following day
      createdBefore: dateRange?.end.copyWith(day: dateRange.end.day + 1),
    ),
    map: (data) => data.data,
  );

  Future<NewsCounts> getNewsCounts() async => send(request: (api) => api.v1NewsCountsGet());

  Future<Bookmark> createBookmark(String newsId) async => send(
    request: (api) => api.v1BookmarksPost(
      body: CreateBookmark(type: BookmarkType.news, itemId: newsId),
    ),
  );

  Future<void> deleteBookmark(String bookmarkId) async =>
      send(request: (api) => api.v1BookmarksBookmarkIdDelete(bookmarkId: bookmarkId));
}
