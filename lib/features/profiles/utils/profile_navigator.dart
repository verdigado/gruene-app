import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:gruene_app/app/constants/route_locations.dart';
import 'package:gruene_app/app/services/api/profile_api_service.dart';
import 'package:gruene_app/app/utils/loading_overlay.dart';
import 'package:gruene_app/app/utils/show_snack_bar.dart';
import 'package:gruene_app/i18n/translations.g.dart';

class ProfileNavigator {
  /// Loads the profile of [userId] and opens its detail screen.
  /// Uses the root-level profile route if [context] is outside the main shell.
  /// Shows a snack bar if the profile does not exist or is not visible.
  Future<void> openByUserId(BuildContext context, String userId) => tryAndNotify(
    context: context,
    function: () async {
      final profile = await GetIt.I<ProfileApiService>().getProfileByUserId(userId);
      if (!context.mounted) return;
      if (profile != null) {
        // Screens outside the main shell live on the root navigator and must not push routes of the shell.
        final isOutsideShell = Navigator.of(context) == Navigator.of(context, rootNavigator: true);
        final location = isOutsideShell ? RouteLocations.profile : RouteLocations.profiles;
        context.push(RouteLocations.getRoute([location, profile.id]), extra: profile);
      } else {
        showSnackBar(context: context, text: t.profiles.profileNotFound);
      }
    },
  );
}
