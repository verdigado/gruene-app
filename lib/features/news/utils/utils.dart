import 'package:gruene_app/app/utils/utils.dart';
import 'package:gruene_app/swagger_generated_code/gruene_api.swagger.dart';

// TODO Temporary workaround for the categories prominently highlighted in the filter dialog
// The categories are Bundesvorstand, Digitalisierung and Wahlen & Wahlkampf
const prominentCategoryIds = ['2680259', '88764', '653'];

extension NewsCategoriesExtension on List<NewsCategory> {
  List<NewsCategory> get sortedCategories {
    final categories = [...this];
    categories.sort((a, b) {
      if (prominentCategoryIds.contains(a.id) && !prominentCategoryIds.contains(b.id)) {
        return -1;
      }
      if (prominentCategoryIds.contains(b.id) && !prominentCategoryIds.contains(a.id)) {
        return 1;
      }
      return a.label.compareTo(b.label);
    });
    return categories;
  }
}

extension NewsCountsExtension on NewsCounts {
  List<Division> get divisionsWithNews => divisions.map((count) => count.division).toList();

  List<NewsCategory> get categoriesWithNews => categories.map((count) => count.category).toList();

  int countOf(Division division) =>
      divisions.firstWhereOrNull((count) => count.division.divisionKey == division.divisionKey)?.count ?? 0;
}

extension ImageVariant on ImageSrcSet {
  Image variant(String type) => srcset.firstWhereOrNull((image) => image.type == type) ?? original;
}
