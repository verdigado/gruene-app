// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:gruene_app/app/api_version/bloc/api_version_cubit.dart';
import 'package:gruene_app/app/api_version/widgets/api_unsupported_notice.dart';
import 'package:gruene_app/app/auth/bloc/auth_bloc.dart';
import 'package:gruene_app/app/constants/routes.dart';
import 'package:gruene_app/app/utils/profile_feature_checker.dart';
import 'package:gruene_app/app/widgets/alert.dart';
import 'package:gruene_app/app/widgets/bottom_navigation.dart';
import 'package:gruene_app/i18n/translations.g.dart';

GoRouter createAppRouter(GlobalKey<NavigatorState> navigatorKey, {required Listenable refreshListenable}) {
  return GoRouter(
    navigatorKey: navigatorKey,
    refreshListenable: refreshListenable,
    initialLocation: Routes.news.path,
    routes: [
      Routes.login,
      Routes.mfaLogin,
      Routes.settings,
      Routes.challengeDetail,
      StatefulShellRoute.indexedStack(
        builder: (context, _, navigationShell) {
          final theme = Theme.of(context);
          Future.delayed(Duration.zero, () {
            if (context.mounted) GetIt.I<ProfileFeatureChecker>().check(context);
          });

          return Scaffold(
            appBar: AppBar(backgroundColor: theme.colorScheme.primary, toolbarHeight: 0),
            body: SafeArea(child: navigationShell),
            bottomNavigationBar: BottomNavigation(navigationShell: navigationShell),
          );
        },
        branches: [
          StatefulShellBranch(routes: [Routes.news]),
          StatefulShellBranch(routes: [Routes.events]),
          StatefulShellBranch(routes: [Routes.campaigns]),
          StatefulShellBranch(routes: [Routes.profiles]),
          StatefulShellBranch(routes: [Routes.mfa]),
          StatefulShellBranch(routes: [Routes.tools]),
        ],
      ),
    ],
    redirect: (context, state) {
      final currentPath = state.uri.toString();

      // Keep only mfa usable if the app version was built against an unsupported API version
      if (context.read<ApiVersionCubit>().state == ApiVersionStatus.unsupported) {
        if (currentPath.startsWith(Routes.mfaLogin.path)) return null;
        _showAlert(navigatorKey, title: t.common.apiUnsupported.title, content: const ApiUnsupportedHint());
        return Routes.mfaLogin.path;
      }

      final isLoginOpen = currentPath.startsWith(Routes.login.path);
      final isMfaOpen = currentPath.startsWith(Routes.mfa.path);

      final authBloc = context.read<AuthBloc>();
      final isLoggedIn = authBloc.state is Authenticated;
      final isLoggedOut = authBloc.state is Unauthenticated;

      if (isLoggedOut && !isMfaOpen) {
        return Routes.login.path;
      }

      if (isLoggedIn && isLoginOpen) {
        return Routes.news.path;
      }
      return null;
    },
  );
}

void _showAlert(GlobalKey<NavigatorState> navigatorKey, {required String title, required Widget content}) {
  WidgetsBinding.instance
    ..addPostFrameCallback((_) {
      final context = navigatorKey.currentContext;
      if (context != null) {
        showAlertDialog(context, title: title, content: content);
      }
    })
    ..ensureVisualUpdate();
}
