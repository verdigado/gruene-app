import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:gruene_app/app/auth/repository/auth_repository.dart';
import 'package:gruene_app/app/models/filter_model.dart';
import 'package:gruene_app/app/screens/future_loading_screen.dart';
import 'package:gruene_app/app/services/api/profile_api_service.dart';
import 'package:gruene_app/app/widgets/paged_list.dart';
import 'package:gruene_app/features/profiles/widgets/profile_list_item.dart';
import 'package:gruene_app/i18n/translations.g.dart';
import 'package:gruene_app/swagger_generated_code/gruene_api.swagger.dart';

class ProfilesList extends StatelessWidget {
  final FilterModel<String> searchFilter;
  final SelectionFilterModel<Division?, List<Division>> divisionFilter;
  final SelectionFilterModel<List<ProfileTag>, List<ProfileTag>> skillsFilter;
  final SelectionFilterModel<List<ProfileTag>, List<ProfileTag>> interestsFilter;

  const ProfilesList({
    super.key,
    required this.searchFilter,
    required this.divisionFilter,
    required this.skillsFilter,
    required this.interestsFilter,
  });

  @override
  Widget build(BuildContext context) {
    final search = searchFilter.current;
    final division = divisionFilter.current;
    final tags = [...skillsFilter.current, ...interestsFilter.current];

    return FutureLoadingScreen(
      load: AuthRepository().getCurrentUserId,
      buildChild: (userId, _) => PagedList<PublicProfile>(
        refetchKey: (search, division?.divisionKey, tags.map((tag) => tag.id).join(',')),
        fetchPage: (offset, limit) => GetIt.I<ProfileApiService>().getProfiles(
          search: search,
          division: division,
          tags: tags,
          offset: offset,
          limit: limit,
        ),
        itemBuilder: (context, profile, _) => ProfileListItem(profile: profile, isUser: profile.userId == userId),
        noResultsMessage: t.profiles.noResults,
      ),
    );
  }
}
