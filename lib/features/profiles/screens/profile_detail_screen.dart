import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:gruene_app/app/constants/constants.dart';
import 'package:gruene_app/app/screens/future_loading_screen.dart';
import 'package:gruene_app/app/services/api/profile_api_service.dart';
import 'package:gruene_app/app/utils/loading_exception.dart';
import 'package:gruene_app/app/widgets/app_bar.dart';
import 'package:gruene_app/features/profiles/widgets/profile_details.dart';
import 'package:gruene_app/features/profiles/widgets/profile_header.dart';
import 'package:gruene_app/i18n/translations.g.dart';
import 'package:gruene_app/swagger_generated_code/gruene_api.swagger.dart';

class ProfileDetailScreen extends StatelessWidget {
  final String? profileId;
  final String? userId;

  const ProfileDetailScreen({super.key, this.profileId, this.userId})
    : assert(profileId != null || userId != null, 'Either profileId or userId must be provided');

  Future<PublicProfile> _loadProfile() async {
    final profileService = GetIt.I<ProfileApiService>();
    final profileId = this.profileId;
    final profile = profileId != null
        ? await profileService.getProfile(profileId)
        : await profileService.getProfileByUserId(userId!);
    if (profile == null) {
      throw LoadingException(message: t.profiles.profileNotFound, close: true);
    }
    return profile;
  }

  @override
  Widget build(BuildContext context) {
    final profile = GoRouterState.of(context).extra as PublicProfile?;

    return Scaffold(
      appBar: MainAppBar(title: t.profiles.title),
      body: FutureLoadingScreen(
        load: profile == null ? _loadProfile : () async => profile,
        buildChild: (profile, extra) => SingleChildScrollView(
          padding: verticalScreenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              ProfileHeader(profile: profile),
              ProfileDetails(profile: profile),
            ],
          ),
        ),
      ),
    );
  }
}
