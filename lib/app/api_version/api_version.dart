import 'package:gruene_app/swagger_generated_code/gruene_api.version.dart';
import 'package:pub_semver/pub_semver.dart';

final appBuildApiVersion = Version.parse(apiSpecVersion);

bool isApiVersionSupported(String apiVersion) =>
    VersionConstraint.compatibleWith(appBuildApiVersion).allows(Version.parse(apiVersion));
