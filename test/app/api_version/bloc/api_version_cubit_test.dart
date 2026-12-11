import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gruene_app/app/api_version/api_version.dart';
import 'package:gruene_app/app/api_version/api_version_cubit.dart';
import 'package:gruene_app/app/services/api/version_api_service.dart';
import 'package:mocktail/mocktail.dart';

class _MockApiInfoApiService extends Mock implements VersionApiService {}

void main() {
  final builtWith = appBuildApiVersion;
  late _MockApiInfoApiService apiInfoService;

  setUp(() {
    apiInfoService = _MockApiInfoApiService();
    GetIt.I.registerSingleton<VersionApiService>(apiInfoService);
  });

  tearDown(() => GetIt.I.reset());

  Future<ApiVersionStatus> check(String liveVersion) async {
    when(() => apiInfoService.getVersion()).thenAnswer((_) async => liveVersion);
    final cubit = ApiVersionCubit();
    await cubit.check();
    return cubit.state;
  }

  test('is supported if the live API is compatible', () async {
    expect(await check('$builtWith'), ApiVersionStatus.supported);
    expect(await check('${builtWith.nextPatch}'), ApiVersionStatus.supported);
  });

  test('is unsupported if the live API has breaking changes', () async {
    expect(await check('${builtWith.nextBreaking}'), ApiVersionStatus.unsupported);
    expect(await check('${builtWith.nextMajor}'), ApiVersionStatus.unsupported);
  });

  test('stays supported if the live version is unknown', () async {
    expect(await check('unknown'), ApiVersionStatus.supported);

    when(() => apiInfoService.getVersion()).thenThrow(Exception('offline'));
    final cubit = ApiVersionCubit();
    await cubit.check();
    expect(cubit.state, ApiVersionStatus.supported);
  });

  test('stays unsupported if a later check fails', () async {
    when(() => apiInfoService.getVersion()).thenAnswer((_) async => '${builtWith.nextBreaking}');
    final cubit = ApiVersionCubit();
    await cubit.check();

    when(() => apiInfoService.getVersion()).thenThrow(Exception('offline'));
    await cubit.check();
    expect(cubit.state, ApiVersionStatus.unsupported);
  });
}
