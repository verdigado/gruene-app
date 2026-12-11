import 'package:build/build.dart';
import 'package:yaml/yaml.dart';

/// Generates the `info.version` of the API spec as a constant, so the app knows which API version it was built against.
Builder apiVersionBuilder(BuilderOptions options) => _ApiVersionBuilder();

class _ApiVersionBuilder implements Builder {
  @override
  final buildExtensions = const {
    '^swaggers/gruene-api.yaml': ['lib/swagger_generated_code/gruene_api.version.dart'],
  };

  @override
  Future<void> build(BuildStep buildStep) async {
    final apiSpec = loadYaml(await buildStep.readAsString(buildStep.inputId)) as YamlMap;
    final version = (apiSpec['info'] as YamlMap)['version'] as String;
    await buildStep.writeAsString(
      buildStep.allowedOutputs.single,
      "// Generated code\n\n/// The `info.version` of ${buildStep.inputId.path}.\nconst apiSpecVersion = '$version';\n",
    );
  }
}
