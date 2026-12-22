import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_keycloak_authenticator/flutter_keycloak_authenticator.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:gruene_app/app/constants/config.dart';
import 'package:gruene_app/app/constants/secure_storage_keys.dart';
import 'package:gruene_app/app/services/ip/ip_service.dart';
import 'package:gruene_app/app/utils/logger.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:uuid/uuid.dart';

/// Sherpa role that marks a guest: someone who helps in the campaign without being a party member.
const _guestRoleId = '47465079'; // Gastzugang Grünes Netz

class AuthRepository {
  /// iOS only: The default ASWebAuthenticationSession can't open deep links in the background.
  /// This would break the MFA setup link, see `openMfaSetupLink`.
  static const _externalUserAgent = ExternalUserAgent.sfSafariViewController;

  static Completer<String?>? _refreshCompleter;
  static Completer<void>? _authorizationCompleter;

  final FlutterAppAuth _appAuth = FlutterAppAuth();
  final _secureStorage = GetIt.instance<FlutterSecureStorage>();
  final AuthenticatorService _authenticatorService = GetIt.I<AuthenticatorService>();
  final IpService _ipService = GetIt.I<IpService>();

  static bool get isAuthorizationInProgress => _authorizationCompleter != null;

  Future<String?> getAccessToken() async => await _secureStorage.read(key: SecureStorageKeys.accessToken);

  Future<String?> getRefreshToken() async => await _secureStorage.read(key: SecureStorageKeys.refreshToken);

  Future<Map<String, dynamic>?> _getAccessTokenClaims() async {
    final accessToken = await getAccessToken();
    return accessToken != null ? JwtDecoder.decode(accessToken) : null;
  }

  Future<String?> getCurrentUserId() async => (await _getAccessTokenClaims())?['uidnumber']?.toString();

  /// The user's groups from the access token:
  /// A division key for each membership and `<divisionKey>_<roleId>` for each role. `null` without an access token.
  Future<List<String>?> getGroups() async {
    final claims = await _getAccessTokenClaims();
    if (claims == null) {
      return null;
    }
    final groups = claims['groups'];
    return groups is List ? groups.map((group) => group.toString()).toList() : [];
  }

  Future<bool> isGuest() async => (await getGroups())?.any((group) => group.endsWith('_$_guestRoleId')) ?? false;

  Future<bool> login({String? loginHint}) async {
    final authenticator = await _authenticatorService.getFirst();
    final loginId = Uuid().v4();
    final pollingTimer = authenticator != null ? _pollForChallenge(authenticator, loginId) : null;
    try {
      final AuthorizationTokenResponse result = await _authorize(
        () => _appAuth.authorizeAndExchangeCode(
          AuthorizationTokenRequest(
            Config.oidcClientId,
            Config.oidcCallbackPath,
            allowInsecureConnections: Config.isDevelopment,
            issuer: Config.oidcIssuer,
            scopes: ['openid', 'profile', 'email', 'offline_access'],
            additionalParameters: {'login_id': loginId},
            externalUserAgent: _externalUserAgent,
            loginHint: loginHint,
          ),
        ),
      );

      await _secureStorage.write(key: SecureStorageKeys.accessToken, value: result.accessToken);
      await _secureStorage.write(key: SecureStorageKeys.idToken, value: result.idToken);
      await _secureStorage.write(key: SecureStorageKeys.refreshToken, value: result.refreshToken);

      logger.d('Login successful');

      return true;
    } on FlutterAppAuthUserCancelledException catch (e) {
      logger.d('Login cancelled: $e');
    } catch (e) {
      logger.w('Login failed: $e');
    } finally {
      stopPolling(pollingTimer);
    }
    return false;
  }

  Future<void> openMfaSetup() async {
    try {
      await _authorize(
        () => _appAuth.authorize(
          AuthorizationRequest(
            Config.oidcClientId,
            Config.oidcCallbackPath,
            allowInsecureConnections: Config.isDevelopment,
            issuer: Config.oidcIssuer,
            scopes: ['openid'],
            additionalParameters: {'kc_action': 'app-register'},
            externalUserAgent: _externalUserAgent,
          ),
        ),
      );
    } on FlutterAppAuthUserCancelledException catch (e) {
      logger.d('MFA setup cancelled: $e');
    }
  }

  Future<T> _authorize<T>(Future<T> Function() authorize) async {
    final completer = Completer<void>();
    _authorizationCompleter = completer;
    try {
      return await authorize();
    } finally {
      _authorizationCompleter = null;
      completer.complete();
    }
  }

  /// Performs a back-channel logout to revoke the offline session.
  /// The flutter_appauth library uses a front-channel logout by default.
  Future<void> _endSession(String refreshToken) async {
    final dio = Dio();

    final Response<void> response = await dio.post(
      '${Config.oidcIssuer}/protocol/openid-connect/logout',
      data: {'client_id': Config.oidcClientId, 'refresh_token': refreshToken},
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );

    final statusCode = response.statusCode;
    if (statusCode != null && (statusCode < 200 || statusCode >= 300)) {
      throw Exception('Back-channel logout failed with status: ${response.statusCode}');
    }
  }

  Future<void> logout() async {
    final refreshToken = await getRefreshToken();
    if (refreshToken != null) {
      try {
        await _endSession(refreshToken);
        logger.d('Logout successful');
      } catch (e) {
        logger.w('Logout failed: $e');
      }
    }

    await _deleteTokens();
  }

  Future<bool> isTokenValid() async {
    final accessToken = await getAccessToken();
    if (accessToken == null) {
      logger.d('No access token found');
      return false;
    }

    final isExpired = JwtDecoder.isExpired(accessToken);
    logger.d('Access token ${isExpired ? 'expired' : 'valid'}');
    return !isExpired;
  }

  Future<String?> refreshAccessToken() async {
    final existing = _refreshCompleter;
    if (existing != null && !existing.isCompleted) {
      logger.d('Token refresh already in progress, awaiting existing attempt');
      return existing.future;
    }

    final completer = Completer<String?>();
    _refreshCompleter = completer;
    // Ensure the future always has a listener so a completeError in the single-caller
    // case is not surfaced as an unhandled async error.
    completer.future.ignore();

    try {
      final result = await _refreshAccessToken();
      completer.complete(result);
      return result;
    } catch (e, stackTrace) {
      completer.completeError(e, stackTrace);
      rethrow;
    } finally {
      _refreshCompleter = null;
    }
  }

  Future<String?> _refreshAccessToken() async {
    // flutter_appauth cannot refresh tokens while the browser is open (Android fails the open authorization instead)
    await _authorizationCompleter?.future;

    final refreshToken = await getRefreshToken();
    if (refreshToken == null) {
      logger.d('No refresh token found');
      return null;
    }

    try {
      final TokenResponse result = await _appAuth
          .token(
            TokenRequest(
              Config.oidcClientId,
              Config.oidcCallbackPath,
              allowInsecureConnections: Config.isDevelopment,
              refreshToken: refreshToken,
              issuer: Config.oidcIssuer,
            ),
          )
          .timeout(const Duration(seconds: 30));

      await _secureStorage.write(key: SecureStorageKeys.accessToken, value: result.accessToken);
      await _secureStorage.write(key: SecureStorageKeys.idToken, value: result.idToken);
      await _secureStorage.write(key: SecureStorageKeys.refreshToken, value: result.refreshToken);
      logger.d('Token refresh successful');
      return result.accessToken;
    } catch (e) {
      logger.w('Token refresh failed: $e');
      final isOffline =
          (e is PlatformException && (e.message?.contains('Unable to resolve host') ?? false)) || e is TimeoutException;
      if (isOffline) {
        // Continue with the existing access token if the app is offline or the refresh timed out
        return getAccessToken();
      }
    }
    return null;
  }

  Future<void> _deleteTokens() async {
    await _secureStorage.delete(key: SecureStorageKeys.accessToken);
    await _secureStorage.delete(key: SecureStorageKeys.idToken);
    await _secureStorage.delete(key: SecureStorageKeys.refreshToken);
    logger.d('Auth tokens deleted successfully');
  }

  Timer _pollForChallenge(Authenticator authenticator, String loginId) {
    final startTime = DateTime.now();
    final timeout = Duration(seconds: 120);

    return Timer.periodic(Duration(seconds: 1), (timer) async {
      try {
        if (DateTime.now().difference(startTime) > timeout) {
          stopPolling(timer);
          return;
        }

        final challenge = await authenticator.fetchChallenge();
        if (challenge != null && challenge.loginId == loginId && await _ipService.isOwnIp(challenge.ipAddress)) {
          stopPolling(timer);
          await authenticator.reply(challenge: challenge, granted: true);
          logger.d('Challenge approved successfully');
        }
      } catch (e) {
        logger.w('Challenge polling failed: $e');
      }
    });
  }

  void stopPolling(Timer? pollingTimer) {
    if (pollingTimer != null && pollingTimer.isActive) {
      pollingTimer.cancel();
    }
  }
}
