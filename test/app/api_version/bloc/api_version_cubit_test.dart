import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gruene_app/app/api_version/api_version.dart';
import 'package:gruene_app/app/api_version/bloc/api_version_cubit.dart';
import 'package:gruene_app/app/services/api/version_api_service.dart';
import 'package:mocktail/mocktail.dart';

class _MockVersionApiService extends Mock implements VersionApiService {}

void main() {
  final builtWith = appBuildApiVersion;
  late _MockVersionApiService versionApiService;

  setUp(() {
    versionApiService = _MockVersionApiService();
    GetIt.I.registerSingleton<VersionApiService>(versionApiService);
  });

  tearDown(() => GetIt.I.reset());

  /// Runs a check on [cubit] (a new one by default) while the live API returns [liveVersion], or fails if it is null.
  Future<ApiVersionStatus> check(String? liveVersion, {ApiVersionCubit? cubit}) async {
    if (liveVersion == null) {
      when(() => versionApiService.getVersion()).thenThrow(Exception('offline'));
    } else {
      when(() => versionApiService.getVersion()).thenAnswer((_) async => liveVersion);
    }
    final checkedCubit = cubit ?? ApiVersionCubit();
    await checkedCubit.check();
    return checkedCubit.state;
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
    expect(await check(null), ApiVersionStatus.supported);
  });

  test('stays unsupported if a later check fails', () async {
    final cubit = ApiVersionCubit();
    expect(await check('${builtWith.nextBreaking}', cubit: cubit), ApiVersionStatus.unsupported);
    expect(await check(null, cubit: cubit), ApiVersionStatus.unsupported);
  });
}
