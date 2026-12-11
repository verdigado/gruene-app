import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:gruene_app/app/api_version/api_version.dart';
import 'package:gruene_app/app/services/api/version_api_service.dart';
import 'package:gruene_app/app/utils/logger.dart';

enum ApiVersionStatus { supported, unsupported }

class ApiVersionCubit extends Cubit<ApiVersionStatus> {
  ApiVersionCubit() : super(ApiVersionStatus.supported);

  Future<void> check() async {
    try {
      final apiVersion = await GetIt.I<VersionApiService>().getVersion();
      emit(isApiVersionSupported(apiVersion) ? ApiVersionStatus.supported : ApiVersionStatus.unsupported);
    } catch (e) {
      logger.w('Failed to check the API version: $e');
    }
  }
}
