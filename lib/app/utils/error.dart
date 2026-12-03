import 'package:flutter_keycloak_authenticator/flutter_keycloak_authenticator.dart';
import 'package:gruene_app/app/utils/loading_exception.dart';
import 'package:gruene_app/i18n/translations.g.dart';
import 'package:http/http.dart';

String getErrorMessage(Object error, {String? defaultMessage}) {
  if (error is LoadingException) {
    return error.message;
  }

  if (error is KeycloakClientException) {
    return switch (error.type) {
      KeycloakExceptionType.networkError => t.error.offline,
      _ => defaultMessage ?? t.error.unknown,
    };
  }

  if (error is ClientException || error.toString().contains('Failed host lookup')) {
    return t.error.offline;
  }
  return defaultMessage ?? t.error.unknown;
}
