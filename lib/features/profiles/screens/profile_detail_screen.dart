import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:gruene_app/app/screens/future_loading_screen.dart';
import 'package:gruene_app/app/services/api/profile_api_service.dart';
import 'package:gruene_app/app/widgets/app_bar.dart';
import 'package:gruene_app/app/widgets/pull_to_refresh.dart';
import 'package:gruene_app/features/profiles/widgets/profile_details.dart';
import 'package:gruene_app/features/profiles/widgets/profile_header.dart';
import 'package:gruene_app/i18n/translations.g.dart';
import 'package:gruene_app/swagger_generated_code/gruene_api.swagger.dart';

class ProfileDetailScreen extends StatelessWidget {
  final String profileId;

  const ProfileDetailScreen({super.key, required this.profileId});

  @override
  Widget build(BuildContext context) {
    final profile = GoRouterState.of(context).extra as PublicProfile?;

    return Scaffold(
      appBar: MainAppBar(title: t.profiles.title),
      body: FutureLoadingScreen(
        load: () => GetIt.I<ProfileApiService>().getProfile(profileId),
        initialData: profile,
        buildChild: (profile, extra) => PullToRefresh.scroll(
          onRefresh: extra.refresh,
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
