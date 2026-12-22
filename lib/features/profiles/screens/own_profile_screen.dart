import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:gruene_app/app/auth/bloc/auth_bloc.dart';
import 'package:gruene_app/app/constants/constants.dart';
import 'package:gruene_app/app/constants/route_locations.dart';
import 'package:gruene_app/app/constants/routes.dart';
import 'package:gruene_app/app/constants/urls.dart';
import 'package:gruene_app/app/screens/future_loading_screen.dart';
import 'package:gruene_app/app/services/api/guest_api_service.dart';
import 'package:gruene_app/app/services/api/profile_api_service.dart';
import 'package:gruene_app/app/utils/open_url.dart';
import 'package:gruene_app/app/utils/profiles.dart';
import 'package:gruene_app/app/utils/utils.dart';
import 'package:gruene_app/app/widgets/app_bar.dart';
import 'package:gruene_app/app/widgets/text_list_item.dart';
import 'package:gruene_app/features/profiles/widgets/profile_details.dart';
import 'package:gruene_app/features/profiles/widgets/profile_header.dart';
import 'package:gruene_app/features/profiles/widgets/profile_visibility_setting.dart';
import 'package:gruene_app/i18n/translations.g.dart';

class OwnProfileScreen extends StatelessWidget {
  const OwnProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isGuest = context.select((AuthBloc bloc) => bloc.state.isGuest);
    return Scaffold(
      appBar: MainAppBar(title: t.profiles.title),
      body: FutureLoadingScreen(
        load: () async {
          final profile = GetIt.I<ProfileApiService>().getSelf();
          final invitationDivisions = GetIt.I<GuestApiService>().getInvitationDivisions();
          return (profile: await profile, invitationDivisions: await invitationDivisions);
        },
        buildChild: (data, extra) => SingleChildScrollView(
          padding: verticalScreenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              OwnProfileHeader(
                profile: data.profile,
                update: (profile) => extra.update((profile: profile, invitationDivisions: data.invitationDivisions)),
              ),
              Column(
                children: [
                  TextListItem(title: t.profiles.search, onPress: () => context.pushNested(Routes.profileSearch.path)),
                  if (data.invitationDivisions.isNotEmpty)
                    TextListItem(title: t.guests.title, onPress: () => context.pushNested(RouteLocations.guests)),
                  TextListItem(
                    title: t.profiles.myMembershipCard,
                    onPress: () => context.pushNested(Routes.membershipCard.path),
                  ),
                  TextListItem(
                    title: t.profiles.visibility.title,
                    onPress: () async {
                      final newProfile = await showProfileVisibilitySetting(context, data.profile);
                      if (newProfile != null) {
                        extra.update((profile: newProfile, invitationDivisions: data.invitationDivisions));
                      }
                    },
                  ),
                ],
              ),
              ProfileDetails(profile: data.profile.publicProfile, isOwnProfile: true),
              if (isGuest)
                Padding(
                  padding: horizontalScreenPadding,
                  child: FilledButton(
                    onPressed: () => openUrl(becomeMemberUrl, context),
                    child: Text(
                      t.error.membersOnly.becomeMember,
                      style: theme.textTheme.titleMedium?.apply(color: theme.colorScheme.surface),
                    ),
                  ),
                ),
              // TODO delete account too?
            ],
          ),
        ),
      ),
    );
  }
}
