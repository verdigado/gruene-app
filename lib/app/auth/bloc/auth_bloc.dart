import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:gruene_app/app/auth/repository/auth_repository.dart';
import 'package:gruene_app/app/services/push_notification/push_notification_service.dart';
import 'package:gruene_app/app/utils/app_settings.dart';
import 'package:gruene_app/app/utils/loading_overlay.dart';
import 'package:gruene_app/app/utils/logger.dart';
import 'package:gruene_app/app/utils/visual_identifier_helper.dart';

class AuthEvent {}

class LoginRequested extends AuthEvent {
  final String? loginHint;

  LoginRequested({this.loginHint});
}

class LogoutRequested extends AuthEvent {
  final BuildContext context;

  LogoutRequested(this.context);
}

class CheckTokenRequested extends AuthEvent {}

class AuthState {
  bool get isGuest => false;
}

class AuthLoading extends AuthState {}

class Authenticated extends AuthState {
  @override
  final bool isGuest;

  Authenticated({required this.isGuest});
}

class Unauthenticated extends AuthState {}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;
  final PushNotificationService _pushNotificationService = GetIt.I<PushNotificationService>();

  Stream<AuthState> get authStateStream => stream;

  AuthBloc(this.authRepository) : super(AuthLoading()) {
    on<LoginRequested>((event, emit) async {
      emit(AuthLoading());
      final success = await authRepository.login(loginHint: event.loginHint);
      if (success) {
        AppSettings.register();
        emit(await _authenticated());
        await _pushNotificationService.updateSubscriptions();
      } else {
        emit(Unauthenticated());
      }
    });

    on<LogoutRequested>((event, emit) async {
      await tryAndNotify(
        function: () async {
          await authRepository.logout();
          await _pushNotificationService.updateSubscriptions();
          AppSettings.register();
          GetIt.I<VisualIdentifierHelper>().reset();
          emit(Unauthenticated());
        },
        context: event.context,
      );
    });

    on<CheckTokenRequested>((event, emit) async {
      emit(AuthLoading());
      final isValid = await authRepository.isTokenValid();
      if (isValid) {
        emit(await _authenticated());
      } else {
        final newAccessToken = await authRepository.refreshAccessToken();
        await _pushNotificationService.updateSubscriptions();
        if (newAccessToken != null) {
          emit(await _authenticated());
        } else {
          emit(Unauthenticated());
        }
      }
    });
  }

  Future<Authenticated> _authenticated() async {
    await _initializeVisualIdentifiers();
    return Authenticated(isGuest: await authRepository.isGuest());
  }

  Future<void> _initializeVisualIdentifiers() async {
    try {
      await GetIt.I<VisualIdentifierHelper>().ensureInitialized();
    } catch (e) {
      logger.e('Failed to initialize visual identifiers', error: e);
    }
  }
}
