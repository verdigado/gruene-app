import 'dart:io';

import 'package:get_it/get_it.dart';
import 'package:gruene_app/app/api_version/api_version.dart';
import 'package:gruene_app/app/services/api/version_api_service.dart';
import 'package:gruene_app/swagger_generated_code/gruene_api.swagger.dart';

/// Fails if the API configured in `.env` is incompatible with the API spec the app is built against.
/// The app would block itself right away otherwise.
Future<void> main() async {
  final env = File('.env').readAsStringSync();
  final apiUrl = RegExp(r'^GRUENE_API_URL=(.+)$', multiLine: true).firstMatch(env)!.group(1)!.trim();
  GetIt.I.registerSingleton<GrueneApi>(GrueneApi.create(baseUrl: Uri.parse(apiUrl)));
  final apiVersion = await VersionApiService().getVersion();

  final isSupported = isApiVersionSupported(apiVersion);
  final result =
      'The app is built against API version $appBuildApiVersion, '
      'which is ${isSupported ? 'compatible' : 'incompatible'} with $apiVersion at $apiUrl.';

  if (!isSupported) {
    stderr.writeln('$result\nUpdate swaggers/gruene-api.yaml from the API and adapt the app.');
    exit(1);
  }
  stdout.writeln(result);
  exit(0);
}
