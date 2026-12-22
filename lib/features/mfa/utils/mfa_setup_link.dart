import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:gruene_app/app/auth/bloc/auth_bloc.dart';
import 'package:gruene_app/app/auth/repository/auth_repository.dart';
import 'package:gruene_app/app/constants/routes.dart';
import 'package:gruene_app/app/utils/error.dart';
import 'package:gruene_app/app/utils/logger.dart';
import 'package:gruene_app/app/widgets/alert.dart';
import 'package:gruene_app/features/mfa/bloc/mfa_bloc.dart';
import 'package:gruene_app/features/mfa/bloc/mfa_event.dart';
import 'package:gruene_app/features/mfa/bloc/mfa_state.dart';
import 'package:gruene_app/features/mfa/utils/setup_mfa.dart';
import 'package:gruene_app/i18n/translations.g.dart';

const _mfaSetupLinkPath = '/mfa-setup';

bool isMfaSetupLink(Uri uri) => uri.path == _mfaSetupLinkPath;

String mfaSetupRoute({required bool isLoggedIn}) => isLoggedIn ? Routes.mfa.path : Routes.mfaLogin.path;

/// Sets up mfa when opening a setup link.
///
/// The link is intercepted natively without changing the route, see `MainActivity.kt` and `AppDelegate.swift`.
/// If the link launches the app, it is opened as deep link instead, see `router.dart`.
void listenForMfaSetupLinks(GlobalKey<NavigatorState> navigatorKey) {
  const MethodChannel('de.gruene.wkapp/mfa_setup_link').setMethodCallHandler((call) async {
    if (call.method != 'onLink') return;
    _openMfaScreen(navigatorKey);
    await openMfaSetupLink(navigatorKey, Uri.parse(call.arguments as String));
  });
}

void _openMfaScreen(GlobalKey<NavigatorState> navigatorKey) {
  final context = navigatorKey.currentContext;
  if (context == null || AuthRepository.isAuthorizationInProgress) return;
  context.push(mfaSetupRoute(isLoggedIn: context.read<AuthBloc>().state is Authenticated));
}

Future<void> openMfaSetupLink(GlobalKey<NavigatorState> navigatorKey, Uri uri) async {
  final bloc = navigatorKey.currentContext?.read<MfaBloc>();

  final activationTokenUrl = Uri.splitQueryString(uri.fragment)['url'];
  if (bloc == null || activationTokenUrl == null || !isValidActivationTokenUrl(activationTokenUrl)) {
    _showError(navigatorKey, t.mfa.setup.error.invalid.title, t.mfa.setup.error.invalid.hint);
    return;
  }

  if (bloc.state.status == MfaStatus.init) {
    await bloc.stream.firstWhere((state) => state.status != MfaStatus.init || state.error != null);
  }
  if (bloc.state.status != MfaStatus.setup) {
    _showError(navigatorKey, t.mfa.setup.error.alreadySetup.title, t.mfa.setup.error.alreadySetup.hint);
    return;
  }

  final result = bloc.stream.firstWhere((state) => !state.isLoading);
  bloc.add(SetupMfa(activationTokenUrl));
  final error = (await result).error;
  if (error != null) _showError(navigatorKey, t.mfa.setup.error.failed.title, getErrorMessage(error));
}

void _showError(GlobalKey<NavigatorState> navigatorKey, String title, String hint) {
  final context = navigatorKey.currentContext;
  // Only show an alert dialog if the login InAppBrowser is not open and would hide it until its closed
  if (context != null && !AuthRepository.isAuthorizationInProgress) {
    showAlertDialog(context, title: title, content: Text(hint));
    return;
  }
  logger.w('MFA setup link failed: $hint');
}
